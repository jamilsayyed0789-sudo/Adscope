export interface RateLimitConfig {
  maxRequests: number;
  windowMs: number;
}

export interface WebhookDeps {
  verifyToken: string;
  appSecret: string;
  store?: WebhookLogStore;
  rateLimit?: RateLimitConfig;
}

export interface InboundMessageRecord {
  phoneNumberId: string;
  metaMessageId: string;
  maskedSender: string;
  messageType: string;
  timestamp: string;
}

export interface StatusUpdateRecord {
  phoneNumberId: string;
  metaMessageId: string;
  status: "sent" | "delivered" | "read" | "failed";
  errorCode?: string;
  errorMessage?: string;
}

export interface WebhookLogStore {
  recordInboundMessage(
    record: InboundMessageRecord,
  ): Promise<{ duplicate: boolean; linked: boolean }>;
  recordStatusUpdate(record: StatusUpdateRecord): Promise<{ updated: boolean }>;
}

const recentMessageIds = new Set<string>();
const rateLimitBuckets = new Map<string, { count: number; resetAtMs: number }>();

export function clearRecentMessageCacheForTests(): void {
  recentMessageIds.clear();
  rateLimitBuckets.clear();
}

function checkRateLimit(
  req: Request,
  config: RateLimitConfig = { maxRequests: 120, windowMs: 60_000 },
): { allowed: boolean; retryAfterSeconds: number } {
  const forwarded = req.headers.get("x-forwarded-for");
  const clientIp =
    req.headers.get("cf-connecting-ip") ??
    (forwarded ? forwarded.split(",")[0].trim() : null) ??
    "unknown";

  const now = Date.now();
  const existing = rateLimitBuckets.get(clientIp);
  if (!existing || now >= existing.resetAtMs) {
    rateLimitBuckets.set(clientIp, { count: 1, resetAtMs: now + config.windowMs });
    return { allowed: true, retryAfterSeconds: 0 };
  }

  existing.count += 1;
  if (existing.count > config.maxRequests) {
    const retryAfterSeconds = Math.max(
      1,
      Math.ceil((existing.resetAtMs - now) / 1000),
    );
    return { allowed: false, retryAfterSeconds };
  }
  return { allowed: true, retryAfterSeconds: 0 };
}

function timingSafeEqual(a: string, b: string): boolean {
  const enc = new TextEncoder();
  const bufA = enc.encode(a);
  const bufB = enc.encode(b);
  if (bufA.length !== bufB.length) return false;
  let diff = 0;
  for (let i = 0; i < bufA.length; i++) {
    diff |= bufA[i] ^ bufB[i];
  }
  return diff === 0;
}

export async function computeHmacSha256Hex(
  secret: string,
  rawBody: string,
): Promise<string> {
  const enc = new TextEncoder();
  const key = await crypto.subtle.importKey(
    "raw",
    enc.encode(secret),
    { name: "HMAC", hash: "SHA-256" },
    false,
    ["sign"],
  );
  const sig = await crypto.subtle.sign("HMAC", key, enc.encode(rawBody));
  return Array.from(new Uint8Array(sig))
    .map((b) => b.toString(16).padStart(2, "0"))
    .join("");
}

export async function verifyMetaSignature(
  rawBody: string,
  signatureHeader: string | null,
  appSecret: string,
): Promise<boolean> {
  if (!signatureHeader || !appSecret) return false;
  const prefix = "sha256=";
  if (!signatureHeader.startsWith(prefix)) return false;
  const providedHex = signatureHeader.slice(prefix.length).toLowerCase();
  const expectedHex = await computeHmacSha256Hex(appSecret, rawBody);
  return timingSafeEqual(providedHex, expectedHex);
}

export function maskPhoneNumber(raw: string): string {
  const cleaned = raw.trim();
  if (cleaned.length <= 4) return "••••";
  const prefix = cleaned.slice(0, cleaned.length >= 6 ? 4 : 2);
  const suffix = cleaned.slice(-2);
  return `${prefix}••••${suffix}`;
}

function mapStatus(
  raw: string | undefined,
): "sent" | "delivered" | "read" | "failed" | null {
  switch (raw) {
    case "sent":
    case "delivered":
    case "read":
    case "failed":
      return raw;
    default:
      return null;
  }
}

export async function handleWebhookRequest(
  req: Request,
  deps: WebhookDeps,
): Promise<Response> {
  const requestId = req.headers.get("x-request-id") ?? crypto.randomUUID();
  const rl = checkRateLimit(req, deps.rateLimit);
  if (!rl.allowed) {
    console.warn(JSON.stringify({ event: "webhook_rate_limited", requestId }));
    return new Response(JSON.stringify({ error: "Too many requests" }), {
      status: 429,
      headers: {
        "content-type": "application/json",
        "retry-after": String(rl.retryAfterSeconds),
        "x-request-id": requestId,
      },
    });
  }

  if (req.method === "GET") {
    const url = new URL(req.url);
    const mode = url.searchParams.get("hub.mode");
    const token = url.searchParams.get("hub.verify_token");
    const challenge = url.searchParams.get("hub.challenge");

    if (
      mode === "subscribe" &&
      token &&
      deps.verifyToken &&
      timingSafeEqual(token, deps.verifyToken) &&
      challenge
    ) {
      console.log(JSON.stringify({ event: "webhook_verify_ok", requestId }));
      return new Response(challenge, {
        status: 200,
        headers: {
          "content-type": "text/plain",
          "x-request-id": requestId,
        },
      });
    }

    console.warn(JSON.stringify({ event: "webhook_verify_failed", requestId }));
    return new Response(JSON.stringify({ error: "Verification failed" }), {
      status: 403,
      headers: {
        "content-type": "application/json",
        "x-request-id": requestId,
      },
    });
  }

  if (req.method !== "POST") {
    return new Response(JSON.stringify({ error: "Method not allowed" }), {
      status: 405,
      headers: {
        "content-type": "application/json",
        "x-request-id": requestId,
      },
    });
  }

  const rawBody = await req.text();
  const signatureHeader = req.headers.get("x-hub-signature-256");

  const validSig = await verifyMetaSignature(
    rawBody,
    signatureHeader,
    deps.appSecret,
  );
  if (!validSig) {
    console.warn(JSON.stringify({ event: "webhook_invalid_signature", requestId }));
    return new Response(JSON.stringify({ error: "Invalid signature" }), {
      status: 401,
      headers: {
        "content-type": "application/json",
        "x-request-id": requestId,
      },
    });
  }

  let payload: Record<string, unknown>;
  try {
    const parsed = JSON.parse(rawBody);
    if (!parsed || typeof parsed !== "object" || Array.isArray(parsed)) {
      throw new Error("Expected JSON object");
    }
    payload = parsed as Record<string, unknown>;
  } catch {
    console.warn(JSON.stringify({ event: "webhook_malformed_json", requestId }));
    return new Response(JSON.stringify({ error: "Malformed JSON payload" }), {
      status: 400,
      headers: {
        "content-type": "application/json",
        "x-request-id": requestId,
      },
    });
  }

  let inboundCount = 0;
  let statusCount = 0;
  let duplicateCount = 0;

  try {
    const entries = Array.isArray(payload.entry) ? payload.entry : [];
    for (const entry of entries) {
      if (!entry || typeof entry !== "object") continue;
      const changes = Array.isArray((entry as Record<string, unknown>).changes)
        ? ((entry as Record<string, unknown>).changes as Array<
            Record<string, unknown>
          >)
        : [];

      for (const change of changes) {
        const value = change?.value as Record<string, unknown> | undefined;
        if (!value || typeof value !== "object") continue;

        const metadata = value.metadata as Record<string, unknown> | undefined;
        const phoneNumberId =
          typeof metadata?.phone_number_id === "string"
            ? metadata.phone_number_id
            : "";

        const messages = Array.isArray(value.messages)
          ? (value.messages as Array<Record<string, unknown>>)
          : [];
        for (const msg of messages) {
          const metaMessageId = typeof msg.id === "string" ? msg.id : "";
          const from = typeof msg.from === "string" ? msg.from : "";
          const msgType = typeof msg.type === "string" ? msg.type : "unknown";
          const timestamp =
            typeof msg.timestamp === "string" ? msg.timestamp : "";

          if (!metaMessageId) continue;
          if (recentMessageIds.has(metaMessageId)) {
            duplicateCount++;
            continue;
          }

          if (deps.store) {
            const res = await deps.store.recordInboundMessage({
              phoneNumberId,
              metaMessageId,
              maskedSender: maskPhoneNumber(from),
              messageType: msgType,
              timestamp,
            });
            if (res.duplicate) {
              duplicateCount++;
              recentMessageIds.add(metaMessageId);
              continue;
            }
          }

          recentMessageIds.add(metaMessageId);
          inboundCount++;
        }

        const statuses = Array.isArray(value.statuses)
          ? (value.statuses as Array<Record<string, unknown>>)
          : [];
        for (const st of statuses) {
          const metaMessageId = typeof st.id === "string" ? st.id : "";
          const mapped = mapStatus(
            typeof st.status === "string" ? st.status : undefined,
          );
          if (!metaMessageId || !mapped) continue;

          const errors = Array.isArray(st.errors)
            ? (st.errors as Array<Record<string, unknown>>)
            : [];
          const firstError = errors[0];
          const errorCode =
            firstError?.code !== undefined
              ? String(firstError.code)
              : undefined;
          const errorMessage =
            typeof firstError?.title === "string" ? firstError.title : undefined;

          if (deps.store) {
            await deps.store.recordStatusUpdate({
              phoneNumberId,
              metaMessageId,
              status: mapped,
              errorCode,
              errorMessage,
            });
          }
          statusCount++;
        }
      }
    }

    console.log(
      JSON.stringify({
        event: "webhook_processed",
        requestId,
        inboundCount,
        statusCount,
        duplicateCount,
      }),
    );

    return new Response(
      JSON.stringify({
        received: true,
        inboundCount,
        statusCount,
        duplicateCount,
      }),
      {
        status: 200,
        headers: {
          "content-type": "application/json",
          "x-request-id": requestId,
        },
      },
    );
  } catch (err) {
    console.error(
      JSON.stringify({
        event: "webhook_processing_error",
        requestId,
        message: err instanceof Error ? err.message : "Unknown error",
      }),
    );
    return new Response(JSON.stringify({ error: "Internal processing error" }), {
      status: 500,
      headers: {
        "content-type": "application/json",
        "x-request-id": requestId,
      },
    });
  }
}

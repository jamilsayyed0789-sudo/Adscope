import test from "node:test";
import assert from "node:assert/strict";
import {
  clearRecentMessageCacheForTests,
  computeHmacSha256Hex,
  handleWebhookRequest,
  type InboundMessageRecord,
  type StatusUpdateRecord,
  type WebhookLogStore,
} from "./handler.ts";

const VERIFY_TOKEN = "test-verify-token";
const APP_SECRET = "test-app-secret";

function createMockStore(): WebhookLogStore & {
  inbound: InboundMessageRecord[];
  statuses: StatusUpdateRecord[];
} {
  const seen = new Set<string>();
  const inbound: InboundMessageRecord[] = [];
  const statuses: StatusUpdateRecord[] = [];

  return {
    inbound,
    statuses,
    async recordInboundMessage(record) {
      if (seen.has(record.metaMessageId)) {
        return { duplicate: true, linked: true };
      }
      seen.add(record.metaMessageId);
      inbound.push(record);
      return { duplicate: false, linked: true };
    },
    async recordStatusUpdate(record) {
      statuses.push(record);
      return { updated: true };
    },
  };
}

async function signedPost(body: string, store?: WebhookLogStore) {
  const hex = await computeHmacSha256Hex(APP_SECRET, body);
  const req = new Request("https://example.com/functions/v1/whatsapp-webhook", {
    method: "POST",
    headers: {
      "content-type": "application/json",
      "x-hub-signature-256": `sha256=${hex}`,
    },
    body,
  });
  return await handleWebhookRequest(req, {
    verifyToken: VERIFY_TOKEN,
    appSecret: APP_SECRET,
    store,
  });
}

test("1. Valid GET verification returns challenge with 200", async () => {
  const req = new Request(
    `https://example.com/functions/v1/whatsapp-webhook?hub.mode=subscribe&hub.verify_token=${VERIFY_TOKEN}&hub.challenge=123456`,
    { method: "GET" },
  );
  const res = await handleWebhookRequest(req, {
    verifyToken: VERIFY_TOKEN,
    appSecret: APP_SECRET,
  });
  assert.equal(res.status, 200);
  assert.equal(await res.text(), "123456");
});

test("2. Invalid GET verification returns 403", async () => {
  const req = new Request(
    "https://example.com/functions/v1/whatsapp-webhook?hub.mode=subscribe&hub.verify_token=wrong&hub.challenge=123456",
    { method: "GET" },
  );
  const res = await handleWebhookRequest(req, {
    verifyToken: VERIFY_TOKEN,
    appSecret: APP_SECRET,
  });
  assert.equal(res.status, 403);
});

test("3. Invalid POST signature returns 401", async () => {
  const req = new Request("https://example.com/functions/v1/whatsapp-webhook", {
    method: "POST",
    headers: {
      "content-type": "application/json",
      "x-hub-signature-256": "sha256=deadbeef",
    },
    body: JSON.stringify({ entry: [] }),
  });
  const res = await handleWebhookRequest(req, {
    verifyToken: VERIFY_TOKEN,
    appSecret: APP_SECRET,
  });
  assert.equal(res.status, 401);
});

test("4. Valid signed POST with malformed JSON returns 400", async () => {
  const res = await signedPost("{not-valid-json");
  assert.equal(res.status, 400);
});

test("5 & 6. Valid signed POST processes incoming text message and deduplicates repeat", async () => {
  clearRecentMessageCacheForTests();
  const store = createMockStore();
  const payload = JSON.stringify({
    object: "whatsapp_business_account",
    entry: [
      {
        changes: [
          {
            value: {
              metadata: { phone_number_id: "1234567890" },
              messages: [
                {
                  from: "919820451230",
                  id: "wamid.HBgMOTE5ODIwNDUxMjMwFQIAERgS",
                  timestamp: "1735280000",
                  type: "text",
                  text: { body: "Hello" },
                },
              ],
            },
          },
        ],
      },
    ],
  });

  const res1 = await signedPost(payload, store);
  assert.equal(res1.status, 200);
  const json1 = await res1.json();
  assert.equal(json1.inboundCount, 1);
  assert.equal(json1.duplicateCount, 0);
  assert.equal(store.inbound.length, 1);
  assert.equal(store.inbound[0].maskedSender, "9198••••30");

  const res2 = await signedPost(payload, store);
  assert.equal(res2.status, 200);
  const json2 = await res2.json();
  assert.equal(json2.inboundCount, 0);
  assert.equal(json2.duplicateCount, 1);
  assert.equal(store.inbound.length, 1);
});

test("7. Valid signed POST processes message status update", async () => {
  const store = createMockStore();
  const payload = JSON.stringify({
    object: "whatsapp_business_account",
    entry: [
      {
        changes: [
          {
            value: {
              metadata: { phone_number_id: "1234567890" },
              statuses: [
                {
                  id: "wamid.status123",
                  status: "delivered",
                },
              ],
            },
          },
        ],
      },
    ],
  });

  const res = await signedPost(payload, store);
  assert.equal(res.status, 200);
  const json = await res.json();
  assert.equal(json.statusCount, 1);
  assert.equal(store.statuses.length, 1);
  assert.equal(store.statuses[0].status, "delivered");
});

test("8. Rate limiter returns 429 with Retry-After when limit is exceeded", async () => {
  clearRecentMessageCacheForTests();
  const limitConfig = { maxRequests: 2, windowMs: 60_000 };

  for (let i = 0; i < 2; i++) {
    const req = new Request(
      `https://example.com/functions/v1/whatsapp-webhook?hub.mode=subscribe&hub.verify_token=${VERIFY_TOKEN}&hub.challenge=ok`,
      { method: "GET", headers: { "x-forwarded-for": "203.0.113.9" } },
    );
    const res = await handleWebhookRequest(req, {
      verifyToken: VERIFY_TOKEN,
      appSecret: APP_SECRET,
      rateLimit: limitConfig,
    });
    assert.equal(res.status, 200);
  }

  const blockedReq = new Request(
    `https://example.com/functions/v1/whatsapp-webhook?hub.mode=subscribe&hub.verify_token=${VERIFY_TOKEN}&hub.challenge=ok`,
    { method: "GET", headers: { "x-forwarded-for": "203.0.113.9" } },
  );
  const blockedRes = await handleWebhookRequest(blockedReq, {
    verifyToken: VERIFY_TOKEN,
    appSecret: APP_SECRET,
    rateLimit: limitConfig,
  });
  assert.equal(blockedRes.status, 429);
  const retryAfter = Number(blockedRes.headers.get("retry-after"));
  assert.ok(retryAfter >= 1);
  assert.ok(blockedRes.headers.get("x-request-id"));
});

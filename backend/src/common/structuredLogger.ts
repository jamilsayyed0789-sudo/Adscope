const SENSITIVE_KEY_PATTERN =
  /(password|token|secret|authorization|api_?key|service_?role|phone|mobile)/i;

export type LogLevel = "info" | "warn" | "error";

export function redactMetadata(
  input: Record<string, unknown> | undefined,
): Record<string, unknown> {
  if (!input) return {};
  const out: Record<string, unknown> = {};
  for (const [key, value] of Object.entries(input)) {
    if (SENSITIVE_KEY_PATTERN.test(key)) {
      out[key] = "[REDACTED]";
    } else if (value && typeof value === "object" && !Array.isArray(value)) {
      out[key] = redactMetadata(value as Record<string, unknown>);
    } else {
      out[key] = value;
    }
  }
  return out;
}

export function formatStructuredLog(params: {
  level: LogLevel;
  event: string;
  requestId: string;
  metadata?: Record<string, unknown>;
}): string {
  return JSON.stringify({
    timestamp: new Date().toISOString(),
    level: params.level,
    event: params.event,
    requestId: params.requestId,
    ...redactMetadata(params.metadata),
  });
}

export function logStructuredEvent(params: {
  level: LogLevel;
  event: string;
  requestId: string;
  metadata?: Record<string, unknown>;
}): void {
  const line = formatStructuredLog(params);
  if (params.level === "error") {
    console.error(line);
  } else if (params.level === "warn") {
    console.warn(line);
  } else {
    console.log(line);
  }
}

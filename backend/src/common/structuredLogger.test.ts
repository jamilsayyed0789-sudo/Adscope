import test from "node:test";
import assert from "node:assert/strict";
import { formatStructuredLog } from "./structuredLogger.ts";

test("formatStructuredLog outputs single-line JSON with requestId and redacts secrets/PII", () => {
  const line = formatStructuredLog({
    level: "info",
    event: "payment_verified",
    requestId: "req-123",
    metadata: {
      plan: "STANDARD",
      password: "secret",
      accessToken: "meta-tok",
      phoneNumber: "+919820451230",
    },
  });

  assert.equal(line.includes("\n"), false);
  const parsed = JSON.parse(line);
  assert.equal(parsed.requestId, "req-123");
  assert.equal(parsed.event, "payment_verified");
  assert.equal(parsed.plan, "STANDARD");
  assert.equal(parsed.password, "[REDACTED]");
  assert.equal(parsed.accessToken, "[REDACTED]");
  assert.equal(parsed.phoneNumber, "[REDACTED]");
});

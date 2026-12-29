import crypto from 'crypto';

/**
 * Verifies Meta WhatsApp Cloud API GET webhook subscription challenge.
 */
export function verifyMetaWebhookChallenge(
  mode: string | undefined,
  token: string | undefined,
  challenge: string | undefined,
  expectedVerifyToken: string,
): { valid: boolean; challenge?: string } {
  if (mode === 'subscribe' && token && token === expectedVerifyToken && challenge) {
    return { valid: true, challenge };
  }
  return { valid: false };
}

/**
 * Verifies Meta X-Hub-Signature-256 HMAC-SHA256 header using constant-time comparison.
 * Rejects all unverified webhook requests.
 */
export function verifyMetaWebhookSignature(
  rawBody: string | Buffer,
  signatureHeader: string | undefined,
  appSecret: string,
): boolean {
  if (!signatureHeader || !appSecret) return false;
  const prefix = 'sha256=';
  if (!signatureHeader.startsWith(prefix)) return false;

  const expectedHex = crypto
    .createHmac('sha256', appSecret)
    .update(rawBody)
    .digest('hex');

  const receivedBuf = Buffer.from(signatureHeader.slice(prefix.length), 'utf8');
  const expectedBuf = Buffer.from(expectedHex, 'utf8');

  if (receivedBuf.length !== expectedBuf.length) return false;
  return crypto.timingSafeEqual(receivedBuf, expectedBuf);
}

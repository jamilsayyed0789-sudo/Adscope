import crypto from 'crypto';

/**
 * Verifies Razorpay Checkout signature (order_id|payment_id) using HMAC-SHA256.
 * Never trust payment success from Flutter without this server-side check.
 */
export function verifyRazorpayCheckoutSignature(
  orderId: string,
  paymentId: string,
  signature: string,
  keySecret: string,
): boolean {
  if (!orderId || !paymentId || !signature || !keySecret) return false;
  const expected = crypto
    .createHmac('sha256', keySecret)
    .update(`${orderId}|${paymentId}`)
    .digest('hex');

  const receivedBuf = Buffer.from(signature, 'utf8');
  const expectedBuf = Buffer.from(expected, 'utf8');
  if (receivedBuf.length !== expectedBuf.length) return false;
  return crypto.timingSafeEqual(receivedBuf, expectedBuf);
}

/**
 * Verifies Razorpay Webhook X-Razorpay-Signature header against raw JSON body.
 */
export function verifyRazorpayWebhookSignature(
  rawBody: string | Buffer,
  signatureHeader: string | undefined,
  webhookSecret: string,
): boolean {
  if (!signatureHeader || !webhookSecret) return false;
  const expected = crypto
    .createHmac('sha256', webhookSecret)
    .update(rawBody)
    .digest('hex');

  const receivedBuf = Buffer.from(signatureHeader, 'utf8');
  const expectedBuf = Buffer.from(expected, 'utf8');
  if (receivedBuf.length !== expectedBuf.length) return false;
  return crypto.timingSafeEqual(receivedBuf, expectedBuf);
}

export class SubscriptionActivationService {
  activateAfterVerifiedPayment(params: {
    orderId: string;
    paymentId: string;
    signature: string;
    keySecret: string;
  }): { activated: boolean; status: 'active' | 'pending_payment'; error?: string } {
    const valid = verifyRazorpayCheckoutSignature(
      params.orderId,
      params.paymentId,
      params.signature,
      params.keySecret,
    );
    if (!valid) {
      return {
        activated: false,
        status: 'pending_payment',
        error: 'Payment signature verification failed.',
      };
    }
    return { activated: true, status: 'active' };
  }
}

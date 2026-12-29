/**
 * Route contract definitions for Adsscope Meta WhatsApp Business Platform API.
 * All Meta secrets (META_APP_SECRET, META_VERIFY_TOKEN, encrypted WABA tokens)
 * remain strictly on the Node.js backend.
 */
export const WHATSAPP_BACKEND_ENDPOINTS = {
  webhookVerify: 'GET /api/v1/webhooks/whatsapp',
  webhookEvents: 'POST /api/v1/webhooks/whatsapp',
  connectEmbeddedSignup: 'POST /api/v1/whatsapp/connect',
  accountStatus: 'GET /api/v1/whatsapp/status',
  disconnectAccount: 'DELETE /api/v1/whatsapp/account',
  sendMessage: 'POST /api/v1/whatsapp/send',
  usageSummary: 'GET /api/v1/whatsapp/usage',
} as const;

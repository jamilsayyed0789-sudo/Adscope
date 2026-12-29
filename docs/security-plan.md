# Adsscope Security & Compliance Plan

> **Scope:** Security architecture for Flutter client, Node.js/TypeScript API, Supabase PostgreSQL, and external providers.

---

## 1. Token Handling & API Authentication
- **Supabase Auth JWTs:** Flutter authenticates via Supabase Auth (`access_token` short-lived JWT + `refresh_token`).
- **Secure Local Storage:** Tokens are stored in Android Keystore-backed `flutter_secure_storage` (never `SharedPreferences` or plain-text files). Passwords are never persisted locally.
- **Backend Verification:** Every protected Node.js route verifies the JWT signature and expiration against Supabase's JWKS/JWT secret and binds `req.userId = jwt.sub`. Client-supplied `user_id` fields are ignored or rejected.

## 2. Supabase Row Level Security (RLS)
- **Enabled on All Tenant Tables:** `user_profiles`, `businesses`, `devices`, `automations`, `automation_rules`, `sms_logs`, `whatsapp_accounts`, `whatsapp_logs`, `call_logs`, `activity_logs`, `user_subscriptions`, `usage_records`, `payments`, `notification_settings`.
- **Customer Policy Pattern:**
  - `SELECT / INSERT / UPDATE / DELETE`: `USING (auth.uid() = user_id)` and `WITH CHECK (auth.uid() = user_id)`.
- **Public Read-Only Catalog:** `subscription_plans` allows `SELECT` for authenticated users (`is_active = true`); writes restricted to `service_role`.
- **Admin Separation:** `service_role` key lives **only** on the Node.js backend, never in Flutter. Admin endpoints check `users.role = 'admin'` and log every administrative mutation.

## 3. Rate Limiting & Input Validation
- **API Rate Limiting:**
  - Auth/OTP endpoints: strict IP + phone/email limits (e.g., 5 OTP requests / 15 min).
  - Dispatch endpoints (`/sms/dispatch`, `/whatsapp/send`, `/calls/events`): per-user token bucket + per-customer-phone cooldown (`automation_rules.cooldown_minutes`) to prevent infinite auto-reply loops.
- **Schema Validation:** All request bodies, query parameters, and path UUIDs are validated at the Node.js boundary (e.g., Zod) before touching the database or external APIs.
- **SQL Injection Prevention:** Parameterized queries / Supabase typed client only; zero string-interpolated SQL.

## 4. Webhook Verification
- **Meta WhatsApp Cloud API:** Verify `X-Hub-Signature-256` HMAC-SHA256 against `META_APP_SECRET` using constant-time comparison on the raw request body.
- **Razorpay:** Verify `X-Razorpay-Signature` HMAC-SHA256 against `RAZORPAY_WEBHOOK_SECRET` before marking any payment `paid` or upgrading `user_subscriptions`.
- **SMS DLR Webhook:** Verify provider HMAC signature or restrict to documented provider IP allowlist; reject unauthenticated payloads.

## 5. Secret & Credential Management
- **Zero Client Secrets:** SMS gateway keys, Meta App Secret, Meta WABA access tokens, Razorpay Key Secret, and Supabase `service_role` key are **never** stored in the Flutter app.
- **Token Encryption at Rest:** `whatsapp_accounts.encrypted_access_token` is encrypted server-side (AES-256-GCM / KMS) using a server-managed encryption key before storage in PostgreSQL.

## 6. Audit Logs & Data Retention
- **Audit Trail:** Record security-sensitive events (login failures, password resets, WABA connect/disconnect, plan changes, admin quota overrides, account deletion requests) with actor ID, timestamp, IP, and action summary.
- **Data Minimisation & Retention:**
  - Store masked phone numbers (`+91 98765 •••10`) for UI history display and SHA-256 hashes (`customer_phone_hash`) for cooldown deduplication.
  - Define retention windows (e.g., 90–180 days for `sms_logs`, `whatsapp_logs`, `call_logs`, `activity_logs`; statutory retention for `payments`/GST invoices).
  - Support GDPR/DPDP-aligned account deletion (`DELETE` or anonymize user/business data while retaining legally required tax invoices).

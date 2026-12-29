# Adsscope Backend Architecture Plan

> **Scope:** Architectural planning document based on the existing Adsscope Flutter UI (`lib/features/`) and service contracts. No backend code, database tables, or external API connections have been created yet.

---

## 1. Screen-to-Backend Data Mapping

| Module | Flutter Screens | Backend Data & Operations Required |
|---|---|---|
| **Splash & Onboarding** | `SplashScreen`, `BusinessProfileSetupScreen`, `SelectChannelsScreen`, `FirstTimeDashboardScreen` | Auth session check, onboarding completion flag, initial business profile creation, selected automation channel preferences. |
| **Authentication** | `LoginScreen`, `PhoneOtpLoginScreen`, `RegistrationScreen`, `ForgotPasswordScreen`, `EmailVerificationScreen`, `RegistrationSuccessScreen` | Supabase Auth (email/password signup, login, password reset, email verification, optional SMS OTP), JWT refresh, user/business bootstrap. |
| **Dashboard** | `DashboardScreen`, `MainShellScreen` | Aggregated overview stats (active/inactive/failed rules, monthly SMS/WhatsApp/call counts, remaining quota, success rate), channel status, 6-month trend, latest 5 activity logs, current subscription summary. |
| **SMS Automation** | `SmsDashboardScreen`, `SmsAutomationListScreen`, `CreateSmsAutomationScreen`, `SmsAutomationDetailsScreen`, `SmsActivityHistoryScreen`, `SmsPermissionsScreen` | SMS rules CRUD, rule toggle, centralized SMS dispatch API, delivery status updates, per-customer SMS quota check, device permission/status telemetry. |
| **WhatsApp Automation** | `WhatsappDashboardScreen`, `WhatsappConnectionScreen`, `WhatsappAutomationListScreen`, `CreateWhatsappAutomationScreen`, `WhatsappTemplatesScreen`, `WhatsappHistoryScreen`, `WhatsappUsageScreen` | Meta Embedded Signup token exchange, WABA & phone number status, template sync & submission, WhatsApp rule CRUD, Cloud API message dispatch, webhook status/inbound processing, conversation usage & Meta billing estimates. |
| **Call Automation** | `CallDashboardScreen`, `CallEventTypesScreen`, `CreateCallAutomationScreen`, `CallAutomationListScreen`, `CallAutomationDetailsScreen`, `CallEventHistoryScreen`, `CallPermissionsScreen` | Call rule CRUD (incoming, missed, rejected, outgoing, unanswered), native call event ingestion from Android, server-triggered SMS or eligible WhatsApp template response, call event history. |
| **Automation Management** | `AllAutomationsScreen`, `AutomationDetailsScreen`, `ChooseAutomationTypeScreen` | Unified cross-channel rule list, filter/search, enable/disable, edit/delete, execution statistics. |
| **Activity History** | `ActivityHistoryScreen`, `ActivityDetailsScreen`, `AutomationActivityStatesScreen` | Unified paginated timeline (`sms_logs` + `whatsapp_logs` + `call_logs` / `activity_logs`), search, channel/status/date filters, retry trigger for failed deliveries. |
| **Subscription & Usage** | `UsagePlanScreen`, `PlanComparisonScreen`, `UpgradeConfirmationScreen`, `SmsUsageDashboardScreen`, `PaymentHistoryScreen`, `InvoiceDetailsScreen`, `PaymentCheckoutScreen`, `BillingAlertsScreen` | Subscription plans catalog, active user subscription, monthly quota vs usage counters, billing alerts, payment order creation, server-side webhook payment verification, GST invoice records. |
| **Profile, Settings & Support** | `ProfileSettingsScreen`, `EditProfileScreen`, `BusinessInformationScreen`, `NotificationSettingsScreen`, `AccountSecurityScreen`, `AndroidPermissionsChecklistScreen`, `HelpSupportScreen`, `CreateSupportTicketScreen`, `AboutAdsscopeScreen` | User profile & avatar, business profile & working hours/timezone/signature, notification preferences, device registration, support ticket submission, account deletion request. |

---

## 2. Proposed Technology Stack Evaluation

| Layer | Proposed Choice | Suitability for Adsscope Scale & Budget |
|---|---|---|
| **Mobile Frontend** | Flutter + Android Native Kotlin (`MethodChannel` / `EventChannel`) | **High fit.** Single codebase already built from Stitch designs; native Kotlin bridges only Android-specific telephony/SMS/permission APIs. |
| **Backend API** | Node.js + TypeScript (REST API, e.g., Fastify/Express) | **High fit.** Low-cost container/PaaS hosting (Railway/Render/Cloud Run), strong TypeScript sharing with JSON schemas, fast webhook handling for Meta & Razorpay. |
| **Auth & Database** | Supabase Auth + Supabase PostgreSQL (with RLS) | **High fit.** Generous free/Pro tier (\$25/mo) covers early commercial scale (thousands of SMBs), built-in JWT auth, PostgreSQL relational integrity, and Row Level Security. |
| **SMS Gateway** | Centralized Indian SMS Provider API (e.g., MSG91 / Twilio / Kaleyra) | **Suitable with regulatory verification.** Required so customers do not manage carrier APIs themselves. **India DLT registration** (Entity ID, Sender ID, Template IDs) must be verified before production SMS sending. |
| **WhatsApp** | Official Meta WhatsApp Business Platform (Cloud API) | **Required & compliant.** Official Embedded Signup, zero browser-scraping ban risk, per-WABA webhook delivery & template approval workflow. |
| **Payments** | Razorpay (or Cashfree / PayU for India) | **High fit.** Native UPI, Cards, NetBanking, GST-ready webhooks, low per-transaction fee (~2%), no raw card storage required in Flutter. |
| **Push Notifications** | Firebase Cloud Messaging (FCM) | **High fit.** Free tier covers unlimited push notifications for failed automation alerts, quota warnings (75%/90%/100%), and renewal reminders. |

---

## 3. Multi-User Architecture

1. **Tenant Isolation:** Every customer belongs to a `user_id` (from `auth.users`) and one or more `businesses` (`business_id`). All operational tables (`automations`, `automation_rules`, `sms_logs`, `whatsapp_accounts`, `whatsapp_logs`, `call_logs`, `activity_logs`, `user_subscriptions`, `usage_records`, `payments`, `notification_settings`) carry `user_id` (and `business_id` where business-scoped).
2. **Defense in Depth:**
   - **Layer 1 (API):** Node.js validates the Supabase JWT on every protected route and derives `user_id` strictly from the verified token — never from request body/query parameters.
   - **Layer 2 (Database RLS):** Supabase Row Level Security policies enforce `auth.uid() = user_id` on customer queries so even direct Supabase client reads cannot cross tenant boundaries.
   - **Layer 3 (Admin Separation):** Admin endpoints (`/api/v1/admin/*`) require a separate `role = 'admin'` claim/check and use a server-side `service_role` client with audit logging; customer tokens are rejected with `403 Forbidden`.

---

## 4. Centralized SMS Gateway Architecture

- **Ownership:** Adsscope owns the master SMS gateway account and API credentials in backend environment/secret storage. **Provider API keys are never embedded in the Flutter APK.**
- **Authorization & Quota Flow:**
  1. Android client (or server rule evaluator) sends an authorized SMS automation event to `POST /api/v1/sms/dispatch`.
  2. Backend verifies JWT, checks active subscription (`user_subscriptions`), checks customer monthly SMS quota (`usage_records.sms_used < sms_quota`), and checks Adsscope's global platform SMS budget (e.g., 10,000 SMS/month safety cap).
  3. If eligible, backend calls the SMS provider API, atomically increments `usage_records.sms_used`, and writes to `sms_logs` and `activity_logs`.
  4. If rejected by quota, provider error, or DLT mismatch, backend logs the failure reason in `sms_logs` (`status = 'failed'`) and triggers an alert if configured.
- **Provider Verification Required:** Dynamic user-written SMS reply text in India is subject to **TRAI DLT template approval** rules; either pre-approved parameterized DLT templates or transactional/service-explicit routes must be verified with the chosen SMS provider before launch.

---

## 5. Official Meta WhatsApp Business Platform Architecture

- **No Unofficial Automation:** Adsscope uses only the official Meta Cloud API (`graph.facebook.com`). No WhatsApp Web scraping or QR-code emulation is used.
- **Onboarding (Embedded Signup):**
  1. Flutter opens Meta Embedded Signup / OAuth flow via backend-issued session URL.
  2. Backend exchanges the OAuth code for a Meta system/business token, retrieves `waba_id` and `phone_number_id`, encrypts the access token at rest, and stores metadata in `whatsapp_accounts`.
- **Webhooks & 24-Hour Service Window:**
  - `GET /api/v1/webhooks/whatsapp` handles Meta's `hub.verify_token` challenge.
  - `POST /api/v1/webhooks/whatsapp` verifies `X-Hub-Signature-256`, ingests incoming customer messages, updates delivery/read statuses in `whatsapp_logs`, and tracks the **24-hour customer service window** (`last_customer_message_at`).
  - Free-form replies are permitted **only** inside an active 24-hour customer-initiated window; outside that window (e.g., missed-call follow-up), only **Meta-approved utility/marketing templates** with documented customer opt-in may be sent.
- **Per-Customer Usage Tracking:** Each sent/delivered message increments `usage_records.whatsapp_sent` and records Meta conversation category (`service`, `utility`, `marketing`, `authentication`) and estimated/actual charges supplied by backend billing.

---

## 6. Confirmed Capabilities vs. Items Requiring Verification

| Category | Confirmed Capabilities | Requires Provider / Device Verification |
|---|---|---|
| **Auth & DB** | Supabase Auth, PostgreSQL, RLS, JWT verification | Custom SMTP deliverability for transactional emails |
| **SMS** | Centralized server-side dispatch, per-user quota & logging | India TRAI DLT template registration for custom user reply text; Play Store `READ_SMS`/`RECEIVE_SMS` approval |
| **WhatsApp** | Meta Cloud API Embedded Signup, template sync, webhook status | Meta App Review & Business Verification for production messaging tiers |
| **Android Calls** | `READ_PHONE_STATE` ringing/idle transitions (OS-dependent) | Incoming/missed/rejected number availability across Android 10–15 & OEMs (Xiaomi/Samsung/Oppo) without Default Dialer role |
| **Payments** | Razorpay order + webhook signature verification + GST invoices | Live Razorpay KYC/merchant onboarding & subscription mandate approval |

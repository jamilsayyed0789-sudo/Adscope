# Adsscope Database Schema Plan (Supabase PostgreSQL)

> **Note:** Planning specification only. No SQL migrations or Supabase tables have been created yet. All primary keys use `UUID` (`gen_random_uuid()`), timestamps use `TIMESTAMPTZ`, and multi-tenant tables include `user_id` for Supabase Row Level Security (RLS).

---

## 1. `users`
Mirrors/extends `auth.users` for application-level role, account status, and soft-deletion tracking.

| Column | Data Type | Key | Required | Purpose |
|---|---|---|---|---|
| `id` | `UUID` | **PK**, **FK** → `auth.users(id)` | Required | Matches Supabase Auth user ID. |
| `email` | `TEXT` | Unique | Required | Primary login email. |
| `mobile_number` | `TEXT` | — | Optional | E.164 mobile number for OTP/alerts. |
| `role` | `TEXT` | — | Required | `'customer'` or `'admin'` (default `'customer'`). |
| `account_status` | `TEXT` | — | Required | `'pending_verification'`, `'active'`, `'suspended'`, `'deleted'`. |
| `email_verified` | `BOOLEAN` | — | Required | Tracks verified email status (default `false`). |
| `onboarding_completed` | `BOOLEAN` | — | Required | Controls first-time setup wizard routing. |
| `created_at` | `TIMESTAMPTZ` | — | Required | Account creation timestamp. |
| `updated_at` | `TIMESTAMPTZ` | — | Required | Last update timestamp. |

---

## 2. `user_profiles`
Stores personal profile fields displayed in `ProfileSettingsScreen` and `EditProfileScreen`.

| Column | Data Type | Key | Required | Purpose |
|---|---|---|---|---|
| `id` | `UUID` | **PK** | Required | Profile record ID. |
| `user_id` | `UUID` | **FK** → `users(id)` (Unique) | Required | Owning user. |
| `full_name` | `TEXT` | — | Required | User's display name. |
| `avatar_url` | `TEXT` | — | Optional | Signed/storage URL for profile photo. |
| `preferred_language` | `TEXT` | — | Required | UI locale (default `'en-IN'`). |
| `created_at` | `TIMESTAMPTZ` | — | Required | Record creation time. |
| `updated_at` | `TIMESTAMPTZ` | — | Required | Last profile update time. |

---

## 3. `businesses`
Stores business workspace settings displayed in `BusinessProfileSetupScreen` and `BusinessInformationScreen`.

| Column | Data Type | Key | Required | Purpose |
|---|---|---|---|---|
| `id` | `UUID` | **PK** | Required | Business workspace ID. |
| `user_id` | `UUID` | **FK** → `users(id)` | Required | Owning customer user. |
| `business_name` | `TEXT` | — | Required | Registered or shop display name. |
| `category` | `TEXT` | — | Optional | e.g., `'Retail & Shop'`, `'Services & Repair'`. |
| `contact_email` | `TEXT` | — | Optional | Public business email. |
| `contact_phone` | `TEXT` | — | Optional | Business phone number. |
| `address` | `TEXT` | — | Optional | Business street/city address. |
| `logo_url` | `TEXT` | — | Optional | Business logo storage URL. |
| `working_hours` | `TEXT` | — | Required | Default `'10:00 AM - 8:30 PM'`. |
| `timezone` | `TEXT` | — | Required | Default `'Asia/Kolkata'`. |
| `default_signature` | `TEXT` | — | Optional | Default auto-reply footer signature. |
| `created_at` | `TIMESTAMPTZ` | — | Required | Creation timestamp. |
| `updated_at` | `TIMESTAMPTZ` | — | Required | Last update timestamp. |

---

## 4. `devices`
Tracks registered Android devices, FCM push tokens, and OS permission telemetry.

| Column | Data Type | Key | Required | Purpose |
|---|---|---|---|---|
| `id` | `UUID` | **PK** | Required | Device record ID. |
| `user_id` | `UUID` | **FK** → `users(id)` | Required | Owning user. |
| `device_uuid` | `TEXT` | — | Required | App-scoped installation identifier. |
| `manufacturer` | `TEXT` | — | Optional | OEM name (e.g., Samsung, Xiaomi) for OEM guidance. |
| `model` | `TEXT` | — | Optional | Android device model. |
| `android_sdk` | `INTEGER` | — | Optional | Android API level (e.g., 34). |
| `app_version` | `TEXT` | — | Optional | Installed Adsscope app version. |
| `fcm_token` | `TEXT` | — | Optional | Firebase Cloud Messaging push token. |
| `permissions_snapshot` | `JSONB` | — | Required | Last reported OS permission states (default `{}`). |
| `is_default_sms_app` | `BOOLEAN` | — | Required | Default SMS handler status (default `false`). |
| `is_default_dialer` | `BOOLEAN` | — | Required | Default Dialer role status (default `false`). |
| `last_seen_at` | `TIMESTAMPTZ` | — | Required | Last heartbeat from Android app. |

---

## 5. `automations`
Top-level unified automation metadata powering `AllAutomationsScreen` and `AutomationDetailsScreen`.

| Column | Data Type | Key | Required | Purpose |
|---|---|---|---|---|
| `id` | `UUID` | **PK** | Required | Automation ID. |
| `user_id` | `UUID` | **FK** → `users(id)` | Required | Tenant owner. |
| `business_id` | `UUID` | **FK** → `businesses(id)` | Required | Associated business workspace. |
| `name` | `TEXT` | — | Required | Human-readable rule name. |
| `channel` | `TEXT` | — | Required | `'sms'`, `'whatsapp'`, or `'call'`. |
| `status` | `TEXT` | — | Required | `'active'`, `'inactive'`, or `'failed'`. |
| `total_executions` | `INTEGER` | — | Required | Total trigger count (default `0`). |
| `success_executions` | `INTEGER` | — | Required | Successful executions (default `0`). |
| `failed_executions` | `INTEGER` | — | Required | Failed executions (default `0`). |
| `last_executed_at` | `TIMESTAMPTZ` | — | Optional | Most recent execution timestamp. |
| `created_at` | `TIMESTAMPTZ` | — | Required | Rule creation timestamp. |
| `updated_at` | `TIMESTAMPTZ` | — | Required | Last modified timestamp. |

---

## 6. `automation_rules`
Channel-specific trigger conditions, schedule constraints, and response payloads linked 1:1/1:N to `automations`.

| Column | Data Type | Key | Required | Purpose |
|---|---|---|---|---|
| `id` | `UUID` | **PK** | Required | Rule configuration ID. |
| `automation_id` | `UUID` | **FK** → `automations(id)` | Required | Parent automation record. |
| `user_id` | `UUID` | **FK** → `users(id)` | Required | Tenant owner (for RLS). |
| `trigger_type` | `TEXT` | — | Required | e.g., `'incoming_sms'`, `'keyword'`, `'missed_call'`, `'rejected_call'`. |
| `match_mode` | `TEXT` | — | Optional | `'contains'`, `'exact'`, or `'all'`. |
| `keywords` | `TEXT[]` | — | Optional | Array of trigger keywords. |
| `caller_scope` | `TEXT` | — | Optional | `'all_callers'`, `'unsaved_only'`, `'saved_only'`. |
| `response_channel` | `TEXT` | — | Required | `'sms'` or `'whatsapp_template'`. |
| `reply_message` | `TEXT` | — | Required | Auto-reply text or template fallback body. |
| `whatsapp_template_name` | `TEXT` | — | Optional | Approved Meta template name if applicable. |
| `active_days` | `INTEGER[]` | — | Required | ISO weekdays `[1..7]` when rule runs. |
| `working_hours_only` | `BOOLEAN` | — | Required | Restrict to business working hours (default `false`). |
| `cooldown_minutes` | `INTEGER` | — | Required | Anti-spam cooldown per customer (default `60`). |

---

## 7. `sms_logs`
Detailed log of centralized SMS gateway dispatches and statuses (`SmsActivityHistoryScreen`).

| Column | Data Type | Key | Required | Purpose |
|---|---|---|---|---|
| `id` | `UUID` | **PK** | Required | SMS log ID. |
| `user_id` | `UUID` | **FK** → `users(id)` | Required | Tenant owner. |
| `automation_id` | `UUID` | **FK** → `automations(id)` | Optional | Triggering automation rule. |
| `customer_phone_masked` | `TEXT` | — | Required | Masked recipient number for UI display. |
| `customer_phone_hash` | `TEXT` | — | Required | SHA-256 hash for cooldown/dedup without plain-text exposure. |
| `incoming_snippet` | `TEXT` | — | Optional | Truncated inbound SMS context if applicable. |
| `reply_body` | `TEXT` | — | Required | Dispatched SMS content. |
| `provider_message_id` | `TEXT` | — | Optional | External SMS gateway reference ID. |
| `status` | `TEXT` | — | Required | `'queued'`, `'sent'`, `'delivered'`, `'failed'`. |
| `failure_reason` | `TEXT` | — | Optional | Carrier, quota, or DLT error detail. |
| `segments_count` | `INTEGER` | — | Required | SMS billing segments (default `1`). |
| `created_at` | `TIMESTAMPTZ` | — | Required | Dispatch timestamp. |

---

## 8. `whatsapp_accounts`
Official Meta WhatsApp Business Platform connection metadata (`WhatsappConnectionScreen`).

| Column | Data Type | Key | Required | Purpose |
|---|---|---|---|---|
| `id` | `UUID` | **PK** | Required | Connection record ID. |
| `user_id` | `UUID` | **FK** → `users(id)` | Required | Tenant owner. |
| `business_id` | `UUID` | **FK** → `businesses(id)` | Required | Associated business. |
| `waba_id` | `TEXT` | — | Required | Meta WhatsApp Business Account ID. |
| `phone_number_id` | `TEXT` | Unique | Required | Meta Cloud API Phone Number ID. |
| `display_phone_masked` | `TEXT` | — | Required | Masked business number for UI. |
| `encrypted_access_token` | `TEXT` | — | Required | Server-side KMS/AES-encrypted Meta token (never returned to client). |
| `token_expires_at` | `TIMESTAMPTZ` | — | Optional | Token expiry timestamp. |
| `connection_status` | `TEXT` | — | Required | `'not_connected'`, `'pending'`, `'connected'`, `'expired'`, `'error'`. |
| `last_synced_at` | `TIMESTAMPTZ` | — | Optional | Last template/account sync timestamp. |
| `created_at` | `TIMESTAMPTZ` | — | Required | Connection creation timestamp. |

---

## 9. `whatsapp_logs`
Logs WhatsApp Cloud API messages, template categories, 24h window eligibility, and Meta statuses (`WhatsappHistoryScreen`).

| Column | Data Type | Key | Required | Purpose |
|---|---|---|---|---|
| `id` | `UUID` | **PK** | Required | WhatsApp log ID. |
| `user_id` | `UUID` | **FK** → `users(id)` | Required | Tenant owner. |
| `whatsapp_account_id` | `UUID` | **FK** → `whatsapp_accounts(id)` | Required | Sending WABA connection. |
| `automation_id` | `UUID` | **FK** → `automations(id)` | Optional | Triggering rule. |
| `meta_message_id` | `TEXT` | Unique | Optional | Meta `wamid` for webhook status correlation. |
| `customer_phone_masked` | `TEXT` | — | Required | Masked customer number. |
| `message_type` | `TEXT` | — | Required | `'service_reply'` or `'template'`. |
| `template_name` | `TEXT` | — | Optional | Template name if template message. |
| `template_category` | `TEXT` | — | Optional | `'service'`, `'utility'`, `'marketing'`, `'authentication'`. |
| `status` | `TEXT` | — | Required | `'sent'`, `'delivered'`, `'read'`, `'failed'`. |
| `failure_reason` | `TEXT` | — | Optional | Meta error code/message (e.g., 24h window closed). |
| `estimated_cost_inr` | `NUMERIC(10,2)` | — | Optional | Backend-calculated Meta conversation charge. |
| `created_at` | `TIMESTAMPTZ` | — | Required | Timestamp of message event. |

---

## 10. `call_logs`
Stores Android call-event detections and resulting automated responses (`CallEventHistoryScreen`).

| Column | Data Type | Key | Required | Purpose |
|---|---|---|---|---|
| `id` | `UUID` | **PK** | Required | Call log ID. |
| `user_id` | `UUID` | **FK** → `users(id)` | Required | Tenant owner. |
| `device_id` | `UUID` | **FK** → `devices(id)` | Optional | Reporting Android device. |
| `automation_id` | `UUID` | **FK** → `automations(id)` | Optional | Matched call rule. |
| `call_event_type` | `TEXT` | — | Required | `'incoming'`, `'missed'`, `'rejected'`, `'outgoing'`, `'unanswered'`. |
| `customer_phone_masked` | `TEXT` | — | Required | Masked caller number (or `'Unknown'` if OS-restricted). |
| `response_action` | `TEXT` | — | Required | `'sms_auto_reply'`, `'whatsapp_template'`, `'none'`. |
| `status` | `TEXT` | — | Required | `'successful'`, `'failed'`, `'skipped'`. |
| `failure_reason` | `TEXT` | — | Optional | Permission, quota, or Meta eligibility reason. |
| `occurred_at` | `TIMESTAMPTZ` | — | Required | Call event timestamp. |

---

## 11. `activity_logs`
Unified timeline table powering `DashboardScreen` (Recent Activity), `ActivityHistoryScreen`, and `ActivityDetailsScreen`.

| Column | Data Type | Key | Required | Purpose |
|---|---|---|---|---|
| `id` | `UUID` | **PK** | Required | Activity event ID. |
| `user_id` | `UUID` | **FK** → `users(id)` | Required | Tenant owner. |
| `automation_id` | `UUID` | **FK** → `automations(id)` | Optional | Associated automation rule. |
| `channel` | `TEXT` | — | Required | `'sms'`, `'whatsapp'`, `'call'`. |
| `source_log_id` | `UUID` | — | Optional | Reference to `sms_logs.id`, `whatsapp_logs.id`, or `call_logs.id`. |
| `event_type_label` | `TEXT` | — | Required | Display label (e.g., `'Missed Call'`, `'Incoming SMS'`). |
| `customer_phone_masked` | `TEXT` | — | Required | Masked customer number. |
| `rule_name` | `TEXT` | — | Required | Snapshot of rule name at execution time. |
| `response_summary` | `TEXT` | — | Required | Short preview of action/reply taken. |
| `status` | `TEXT` | — | Required | `'successful'`, `'failed'`, `'pending'`. |
| `failure_reason` | `TEXT` | — | Optional | Error explanation for `ActivityDetailsScreen`. |
| `occurred_at` | `TIMESTAMPTZ` | — | Required | Execution timestamp (indexed DESC). |

---

## 12. `subscription_plans`
Catalog of commercial plans (`PlanComparisonScreen`).

| Column | Data Type | Key | Required | Purpose |
|---|---|---|---|---|
| `id` | `UUID` | **PK** | Required | Plan ID. |
| `code` | `TEXT` | Unique | Required | `'starter'`, `'standard'`, `'business'`. |
| `name` | `TEXT` | — | Required | Display name. |
| `monthly_price_inr` | `INTEGER` | — | Required | Monthly price in INR. |
| `annual_price_inr` | `INTEGER` | — | Required | Annual price in INR. |
| `monthly_sms_quota` | `INTEGER` | — | Required | Included SMS messages per billing cycle. |
| `features` | `JSONB` | — | Required | Array of plan feature bullets. |
| `is_popular` | `BOOLEAN` | — | Required | Highlights recommended plan (default `false`). |
| `is_active` | `BOOLEAN` | — | Required | Controls visibility for new signups. |

---

## 13. `user_subscriptions`
Tracks each customer's active/historical subscription (`UsagePlanScreen`, `UpgradeConfirmationScreen`).

| Column | Data Type | Key | Required | Purpose |
|---|---|---|---|---|
| `id` | `UUID` | **PK** | Required | Subscription ID. |
| `user_id` | `UUID` | **FK** → `users(id)` | Required | Subscribing user. |
| `plan_id` | `UUID` | **FK** → `subscription_plans(id)` | Required | Current plan. |
| `billing_cycle` | `TEXT` | — | Required | `'monthly'` or `'annual'`. |
| `status` | `TEXT` | — | Required | `'active'`, `'past_due'`, `'cancelled'`, `'expired'`. |
| `auto_renew` | `BOOLEAN` | — | Required | Auto-renewal preference (default `true`). |
| `current_period_start` | `TIMESTAMPTZ` | — | Required | Billing cycle start. |
| `current_period_end` | `TIMESTAMPTZ` | — | Required | Renewal/expiry date. |
| `created_at` | `TIMESTAMPTZ` | — | Required | Subscription start timestamp. |

---

## 14. `usage_records`
Monthly per-customer quota counters (`SmsUsageDashboardScreen`, `WhatsappUsageScreen`).

| Column | Data Type | Key | Required | Purpose |
|---|---|---|---|---|
| `id` | `UUID` | **PK** | Required | Usage record ID. |
| `user_id` | `UUID` | **FK** → `users(id)` | Required | Tenant owner. |
| `subscription_id` | `UUID` | **FK** → `user_subscriptions(id)` | Required | Active subscription for period. |
| `billing_month` | `TEXT` | — | Required | Format `'YYYY-MM'` (unique per `user_id`). |
| `sms_quota` | `INTEGER` | — | Required | Snapshot of cycle SMS allowance. |
| `sms_used` | `INTEGER` | — | Required | Atomically incremented SMS counter. |
| `whatsapp_sent` | `INTEGER` | — | Required | WhatsApp messages sent in cycle. |
| `whatsapp_estimated_inr` | `NUMERIC(10,2)` | — | Required | Sum of Meta conversation charges. |
| `call_events_detected` | `INTEGER` | — | Required | Call events processed in cycle. |
| `updated_at` | `TIMESTAMPTZ` | — | Required | Last counter update. |

---

## 15. `payments`
Records Razorpay/gateway orders, verified transactions, and GST invoice metadata (`PaymentHistoryScreen`, `InvoiceDetailsScreen`, `PaymentCheckoutScreen`).

| Column | Data Type | Key | Required | Purpose |
|---|---|---|---|---|
| `id` | `UUID` | **PK** | Required | Payment record ID. |
| `user_id` | `UUID` | **FK** → `users(id)` | Required | Paying customer. |
| `subscription_id` | `UUID` | **FK** → `user_subscriptions(id)` | Optional | Associated subscription. |
| `plan_id` | `UUID` | **FK** → `subscription_plans(id)` | Required | Purchased plan. |
| `invoice_number` | `TEXT` | Unique | Required | Human-readable invoice ID (e.g., `ADS-2026-001`). |
| `gateway` | `TEXT` | — | Required | e.g., `'razorpay'`. |
| `gateway_order_id` | `TEXT` | Unique | Required | Server-created gateway order ID. |
| `gateway_payment_id` | `TEXT` | — | Optional | Verified payment transaction ID. |
| `payment_method` | `TEXT` | — | Optional | `'upi'`, `'card'`, `'netbanking'`. |
| `subtotal_inr` | `NUMERIC(10,2)` | — | Required | Pre-tax amount after coupon discount. |
| `gst_inr` | `NUMERIC(10,2)` | — | Required | 18% GST amount. |
| `total_inr` | `NUMERIC(10,2)` | — | Required | Final payable amount. |
| `status` | `TEXT` | — | Required | `'created'`, `'paid'`, `'failed'`, `'refunded'`. |
| `paid_at` | `TIMESTAMPTZ` | — | Optional | Webhook-verified payment timestamp. |
| `created_at` | `TIMESTAMPTZ` | — | Required | Order creation timestamp. |

---

## 16. `notification_settings`
Per-user alert toggles matching `NotificationSettingsScreen`.

| Column | Data Type | Key | Required | Purpose |
|---|---|---|---|---|
| `id` | `UUID` | **PK** | Required | Settings record ID. |
| `user_id` | `UUID` | **FK** → `users(id)` (Unique) | Required | Owning user. |
| `sms_alerts` | `BOOLEAN` | — | Required | SMS automation alerts (default `true`). |
| `whatsapp_alerts` | `BOOLEAN` | — | Required | WhatsApp automation alerts (default `true`). |
| `call_alerts` | `BOOLEAN` | — | Required | Call automation alerts (default `true`). |
| `failed_automation_alerts` | `BOOLEAN` | — | Required | Failed execution alerts (default `true`). |
| `usage_notifications` | `BOOLEAN` | — | Required | General usage alerts (default `true`). |
| `low_sms_balance_warning` | `BOOLEAN` | — | Required | 75%/90%/100% SMS threshold alerts (default `true`). |
| `subscription_notifications` | `BOOLEAN` | — | Required | Renewal & billing alerts (default `true`). |
| `product_updates` | `BOOLEAN` | — | Required | Product announcements (default `false`). |
| `updated_at` | `TIMESTAMPTZ` | — | Required | Last updated timestamp. |

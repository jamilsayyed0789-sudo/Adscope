# Adsscope REST API Endpoints Plan

> **Base URL:** `/api/v1`  
> **Authentication:** Unless marked `Public` or `Webhook Signature`, all endpoints require `Authorization: Bearer <supabase_jwt>` verified by the Node.js API gateway. Admin routes additionally require `role == 'admin'`.

---

## 1. Authentication
*(Core email/password signup, login, reset, and email verification are handled via Supabase Auth SDK/REST; backend endpoints handle workspace bootstrap and optional OTP.)*

| Method | Path | Purpose | Auth |
|---|---|---|---|
| `POST` | `/auth/bootstrap` | Initialize `users`, `user_profiles`, `businesses`, and default `notification_settings` after Supabase signup. | Bearer JWT |
| `POST` | `/auth/otp/request` | Request SMS OTP for `PhoneOtpLoginScreen` (if enabled). | Public (Rate-limited) |
| `POST` | `/auth/otp/verify` | Verify 6-digit phone OTP and issue session. | Public (Rate-limited) |
| `POST` | `/auth/logout` | Revoke device FCM token on sign-out. | Bearer JWT |

## 2. User Profile & Devices

| Method | Path | Purpose | Auth |
|---|---|---|---|
| `GET` | `/profile` | Fetch `users` + `user_profiles` + onboarding state. | Bearer JWT |
| `PATCH` | `/profile` | Update `full_name`, `mobile_number`, `avatar_url`, `onboarding_completed`. | Bearer JWT |
| `PUT` | `/profile/notifications` | Update `notification_settings` toggles. | Bearer JWT |
| `POST` | `/devices/register` | Register/update Android device, FCM token, and `permissions_snapshot`. | Bearer JWT |
| `POST` | `/profile/delete-request` | Initiate account deletion workflow with audit log. | Bearer JWT |

## 3. Business Settings

| Method | Path | Purpose | Auth |
|---|---|---|---|
| `GET` | `/business` | Fetch active business profile (`businesses`). | Bearer JWT |
| `PUT` | `/business` | Create or update business name, category, address, working hours, timezone, signature. | Bearer JWT |

## 4. Automations (Unified)

| Method | Path | Purpose | Auth |
|---|---|---|---|
| `GET` | `/automations` | List unified automations with optional `?channel=`, `?status=`, `?q=` filters. | Bearer JWT |
| `GET` | `/automations/:id` | Fetch single automation + rule configuration + execution stats. | Bearer JWT |
| `POST` | `/automations` | Create a new automation and its `automation_rules` row. | Bearer JWT |
| `PATCH` | `/automations/:id` | Update rule configuration or toggle active/inactive status. | Bearer JWT |
| `DELETE` | `/automations/:id` | Delete an automation rule owned by the user. | Bearer JWT |

## 5. SMS Automation

| Method | Path | Purpose | Auth |
|---|---|---|---|
| `GET` | `/sms/summary` | Fetch SMS dashboard metrics, active rules count, and monthly quota usage. | Bearer JWT |
| `POST` | `/sms/dispatch` | Authorize and send an automated SMS via Adsscope's centralized SMS gateway, enforcing quota. | Bearer JWT |
| `GET` | `/sms/logs` | Paginated SMS delivery logs (`sms_logs`) with status filter. | Bearer JWT |

## 6. WhatsApp Business Platform

| Method | Path | Purpose | Auth |
|---|---|---|---|
| `GET` | `/whatsapp/account` | Get connected Meta WABA/phone number status (`whatsapp_accounts`). | Bearer JWT |
| `POST` | `/whatsapp/connect/init` | Generate Meta Embedded Signup / OAuth state & URL. | Bearer JWT |
| `POST` | `/whatsapp/connect/callback` | Exchange Meta OAuth code for encrypted token and save WABA details. | Bearer JWT |
| `DELETE` | `/whatsapp/account` | Disconnect Meta WhatsApp Business account. | Bearer JWT |
| `GET` | `/whatsapp/templates` | List synced Meta message templates and approval statuses. | Bearer JWT |
| `POST` | `/whatsapp/templates/sync` | Trigger live template status sync from Meta Graph API. | Bearer JWT |
| `POST` | `/whatsapp/send` | Send eligible 24h service reply or approved Meta template message. | Bearer JWT |
| `GET` | `/whatsapp/logs` | Paginated `whatsapp_logs` with status filter (`sent`, `delivered`, `read`, `failed`). | Bearer JWT |
| `GET` | `/whatsapp/usage` | Fetch WhatsApp conversation counts and Meta cost estimates. | Bearer JWT |

## 7. Call Automation

| Method | Path | Purpose | Auth |
|---|---|---|---|
| `GET` | `/calls/summary` | Fetch call automation dashboard metrics and recent events. | Bearer JWT |
| `POST` | `/calls/events` | Ingest Android call event (`incoming`, `missed`, `rejected`, `outgoing`, `unanswered`) and execute eligible SMS/WhatsApp response. | Bearer JWT |
| `GET` | `/calls/logs` | Paginated `call_logs` with event-type and status filters. | Bearer JWT |

## 8. Activity Logs & Dashboard

| Method | Path | Purpose | Auth |
|---|---|---|---|
| `GET` | `/dashboard` | Aggregated home dashboard payload (overview stats, channel statuses, 6-month trend, latest 5 activities, subscription summary). | Bearer JWT |
| `GET` | `/activity` | Unified paginated `activity_logs` with `?channel=`, `?status=`, `?from=`, `?to=`, `?sort=`, `?q=`. | Bearer JWT |
| `GET` | `/activity/:id` | Detailed activity record for `ActivityDetailsScreen`. | Bearer JWT |
| `POST` | `/activity/:id/retry` | Retry a failed SMS or WhatsApp delivery if quota and rules permit. | Bearer JWT |

## 9. Usage

| Method | Path | Purpose | Auth |
|---|---|---|---|
| `GET` | `/usage/current` | Fetch current billing month `usage_records` (SMS quota/used, WhatsApp sent/estimate, call events). | Bearer JWT |
| `GET` | `/usage/history` | Monthly usage trend for charts (`DashboardScreen`, `SmsUsageDashboardScreen`). | Bearer JWT |

## 10. Subscription

| Method | Path | Purpose | Auth |
|---|---|---|---|
| `GET` | `/subscriptions/plans` | List active `subscription_plans`. | Bearer JWT (or Public) |
| `GET` | `/subscriptions/current` | Fetch customer's active `user_subscriptions` record. | Bearer JWT |
| `PATCH` | `/subscriptions/current` | Update `auto_renew` or schedule plan downgrade/cancellation. | Bearer JWT |

## 11. Payments & Invoices

| Method | Path | Purpose | Auth |
|---|---|---|---|
| `POST` | `/payments/orders` | Create Razorpay order with server-computed subtotal, coupon discount, and 18% GST. | Bearer JWT |
| `POST` | `/payments/verify` | Verify Razorpay payment signature server-side and activate/upgrade `user_subscriptions`. | Bearer JWT |
| `GET` | `/payments/history` | List customer `payments` / invoices. | Bearer JWT |
| `GET` | `/payments/:id/invoice` | Fetch invoice details (or signed PDF URL). | Bearer JWT |

## 12. Webhooks (External Providers)

| Method | Path | Purpose | Auth |
|---|---|---|---|
| `GET` | `/webhooks/whatsapp` | Meta Cloud API webhook verification challenge. | Verify Token |
| `POST` | `/webhooks/whatsapp` | Receive Meta inbound messages & delivery/read status updates. | `X-Hub-Signature-256` |
| `POST` | `/webhooks/razorpay` | Authoritative async payment capture/failure confirmation. | `X-Razorpay-Signature` |
| `POST` | `/webhooks/sms-dlr` | Carrier delivery receipts (DLR) from centralized SMS provider. | Provider Signature / IP Allowlist |

## 13. Admin Management

| Method | Path | Purpose | Auth |
|---|---|---|---|
| `GET` | `/admin/overview` | Platform-wide metrics, global SMS budget consumption (e.g., 10,000/mo cap), and failure rates. | Bearer JWT + `admin` |
| `GET` | `/admin/customers` | Search customers, view subscription status and quota usage (no raw message bodies exposed by default). | Bearer JWT + `admin` |
| `PATCH` | `/admin/customers/:id/quota` | Adjust customer quota override or suspend abusive accounts. | Bearer JWT + `admin` |
| `PATCH` | `/admin/plans/:id` | Update `subscription_plans` pricing or SMS quotas. | Bearer JWT + `admin` |

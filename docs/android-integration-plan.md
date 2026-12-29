# Adsscope Android Native Integration Plan (Kotlin)

> **Scope:** Native Android architecture bridging Flutter (`MethodChannel` / `EventChannel`) to Android OS telephony, SMS, permissions, and background services. **No Kotlin changes or Play permissions have been added yet.**

---

## 1. Functionality Requiring Native Kotlin Integration

| Feature | Flutter Interface | Native Kotlin Component |
|---|---|---|
| **SMS Permissions & Handler Check** | `AndroidSmsService` (`lib/features/sms_automation/data/android_sms_service.dart`) | `SmsBridgePlugin` (`ActivityResultContracts.RequestMultiplePermissions`, `RoleManager.ROLE_SMS` check) |
| **Incoming SMS Detection** | Event stream (`EventChannel`) | `SmsBroadcastReceiver` (`android.provider.Telephony.SMS_RECEIVED`) |
| **Call Permissions & Dialer Check** | `AndroidCallEventService` (`lib/features/call_automation/data/android_call_service.dart`) | `CallBridgePlugin` (`READ_PHONE_STATE`, `READ_CALL_LOG`, `RoleManager.ROLE_DIALER` check) |
| **Call Event Detection** | Event stream (`EventChannel`) | `CallStateReceiver` (`TelephonyManager` / `TelephonyCallback` on API 31+ / `PhoneStateListener` on API < 31) |
| **Background Reliability** | Device Settings Deep Links | `ForegroundService` (optional user-enabled persistent notification) + `WorkManager` retry queue + OEM Battery Optimization Settings intent |

---

## 2. Call Event Detection Analysis

| Call Event | Android Detection Mechanism | Technical Reliability & OS Restrictions |
|---|---|---|
| **Incoming Call** | `EXTRA_STATE_RINGING` | **Confirmed** when `READ_PHONE_STATE` is granted. **Phone number requires `READ_CALL_LOG`** on Android 9+ (otherwise `null` / empty). |
| **Missed Call** | Transition `RINGING` → `IDLE` without `OFFHOOK` | **Inferred** from state transitions; verifying missed vs answered reliably uses `READ_CALL_LOG` query after `IDLE`. |
| **Rejected Call** | `RINGING` → `IDLE` without `OFFHOOK` | **Cannot be reliably distinguished from Missed Call** via standard `TelephonyManager` without `CallScreeningService` / Default Dialer role. |
| **Outgoing Call** | `OFFHOOK` without prior `RINGING` | **Confirmed** for state transition; dialed number requires `READ_CALL_LOG` or `PROCESS_OUTGOING_CALLS` (deprecated API 29). |
| **Unanswered Outgoing Call** | `OFFHOOK` → `IDLE` | **Limited.** Android does not expose remote ring/answer state to non-system apps; requires `CallLog.Calls.DURATION == 0` check via `READ_CALL_LOG`. |

---

## 3. Incoming SMS & Centralized Dispatch Flow
1. **Detection:** When `RECEIVE_SMS` is granted and Adsscope's listener is active, `SmsBroadcastReceiver` extracts sender + message snippet and forwards to Flutter/background worker.
2. **Server-Side Reply (Recommended):** Rather than calling `SmsManager.sendTextMessage()` directly from the device (which requires `SEND_SMS` and risks Google Play rejection), the Android worker calls `POST /api/v1/sms/dispatch` on the Node.js backend, which dispatches via Adsscope's centralized SMS gateway and enforces subscription quotas.
3. **Device-Based Sending (Only if Play-Approved):** `SEND_SMS` is restricted by Google Play's SMS/Call Log policy and should only be requested if Adsscope qualifies for an approved Play exception or distributes an enterprise/sideload build.

---

## 4. Android Permissions Required

| Permission | Android Version Notes | Google Play Policy Risk |
|---|---|---|
| `READ_PHONE_STATE` | Runtime permission (API 23+) | Low–Medium (standard permission) |
| `READ_CALL_LOG` | Runtime permission; required on API 28+ to read caller number | **High** — Google Play restricts `READ_CALL_LOG` to Default Dialer or approved core-functionality exceptions |
| `RECEIVE_SMS` / `READ_SMS` | Runtime permission | **High** — Google Play restricts SMS permissions to Default SMS Handler or approved exceptions |
| `POST_NOTIFICATIONS` | Runtime permission required on **Android 13+ (API 33+)** | Low (standard notification permission) |
| `READ_CONTACTS` | Optional runtime permission (for saved/unsaved caller filter) | Low (with clear user disclosure) |

---

## 5. Background Execution & OEM Manufacturer Restrictions
- **Android 8+ Background Limits:** Implicit `BroadcastReceiver`s cannot run indefinitely in the background. Reliable call/SMS detection while the app is closed requires either:
  - Manifest-registered receivers for allowed broadcasts + `WorkManager` for network dispatch, **or**
  - A user-visible `ForegroundService` (`foregroundServiceType="phoneCall"` or `"dataSync"` on Android 14+) with a persistent status notification.
- **OEM Restrictions:** Xiaomi (MIUI/HyperOS), Oppo/Realme (ColorOS), Vivo (FuntouchOS), OnePlus (OxygenOS), and Samsung (One UI) aggressively kill background processes and block autostart.
- **Mitigation in UI:** `AndroidPermissionsChecklistScreen` already includes `"Background Activity Guidance"` to direct users to `ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` / OEM App Info settings, without claiming 100% background delivery on all devices.

---

## 6. Confirmed vs. Device/Policy-Dependent Capabilities
- **Confirmed:** Runtime permission checks/requests via Kotlin `MethodChannel`, `POST_NOTIFICATIONS` on Android 13+, `WorkManager` reliable API retry queue, and opening Android App Settings / Battery Optimization screens.
- **Requires Play Policy & Device Verification:** Approving `READ_CALL_LOG` / `RECEIVE_SMS` on Google Play Store, distinguishing `Rejected` vs `Missed` calls without Default Dialer role, and OEM background survival on Xiaomi/Oppo/Vivo devices.

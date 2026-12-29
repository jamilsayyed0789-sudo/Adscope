package com.adsscope.adsscope

import android.Manifest
import android.annotation.SuppressLint
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.CallLog
import android.telephony.SmsManager
import android.telephony.SubscriptionManager
import android.telephony.TelephonyManager
import android.util.Log
import androidx.core.content.ContextCompat
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale
import java.util.UUID

/**
 * Background BroadcastReceiver for Android call events (incoming, missed,
 * rejected, outgoing) that dispatches configured SIM-based SMS replies.
 */
class CallAutoReplyReceiver : BroadcastReceiver() {

    companion object {
        const val PREFS_NAME = "adsscope_call_auto_reply"
        private const val TAG = "AdsscopeCallSms"
        private val LETTERS_REGEX = Regex("[A-Za-z]")
    }

    override fun onReceive(context: Context?, intent: Intent?) {
        if (context == null || intent == null) return
        if (intent.action == Intent.ACTION_BOOT_COMPLETED) return
        if (intent.action != TelephonyManager.ACTION_PHONE_STATE_CHANGED) return

        val callPrefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val enabled = callPrefs.getBoolean("call_automation_enabled", false)
        val authorized = callPrefs.getBoolean("sms_sending_authorized", false)
        if (!enabled || !authorized) {
            val msg = "Skipped: enabled=$enabled, authorized=$authorized"
            Log.d(TAG, msg)
            recordDiagnostic(context, msg)
            return
        }

        if (!isGranted(context, Manifest.permission.READ_PHONE_STATE) ||
            !isGranted(context, Manifest.permission.SEND_SMS)
        ) {
            val msg = "Skipped: missing READ_PHONE_STATE or SEND_SMS"
            Log.d(TAG, msg)
            recordDiagnostic(context, msg)
            return
        }

        val state = intent.getStringExtra(TelephonyManager.EXTRA_STATE) ?: return
        @Suppress("DEPRECATION")
        val extraNumber = intent.getStringExtra(TelephonyManager.EXTRA_INCOMING_NUMBER)?.trim() ?: ""

        val lastState = callPrefs.getString("last_call_state", TelephonyManager.EXTRA_STATE_IDLE)
            ?: TelephonyManager.EXTRA_STATE_IDLE
        val sawOffhook = callPrefs.getBoolean("saw_offhook", false)
        val dispatchedRinging = callPrefs.getBoolean("dispatched_ringing", false)
        val storedNumber = callPrefs.getString("pending_number", "") ?: ""
        val activeNumber = extraNumber.ifEmpty { storedNumber }

        when (state) {
            TelephonyManager.EXTRA_STATE_RINGING -> {
                val shouldDispatch = activeNumber.isNotEmpty() && !dispatchedRinging
                callPrefs.edit()
                    .putString("last_call_state", state)
                    .putBoolean("saw_offhook", false)
                    .putString("pending_number", activeNumber)
                    .putString("call_direction", "incoming")
                    .putBoolean("dispatched_ringing", dispatchedRinging || shouldDispatch)
                    .apply()

                if (shouldDispatch) {
                    dispatchForEvent(context, "incomingCall", activeNumber)
                }
            }
            TelephonyManager.EXTRA_STATE_OFFHOOK -> {
                val direction = if (lastState == TelephonyManager.EXTRA_STATE_IDLE) {
                    "outgoing"
                } else {
                    callPrefs.getString("call_direction", "incoming") ?: "incoming"
                }
                callPrefs.edit()
                    .putString("last_call_state", state)
                    .putBoolean("saw_offhook", true)
                    .putString("pending_number", activeNumber)
                    .putString("call_direction", direction)
                    .apply()

                if (direction == "outgoing" && activeNumber.isNotEmpty() &&
                    lastState == TelephonyManager.EXTRA_STATE_IDLE
                ) {
                    dispatchForEvent(context, "outgoingCall", activeNumber)
                }
            }
            TelephonyManager.EXTRA_STATE_IDLE -> {
                val direction = callPrefs.getString("call_direction", "incoming") ?: "incoming"
                callPrefs.edit()
                    .putString("last_call_state", state)
                    .putBoolean("saw_offhook", false)
                    .putBoolean("dispatched_ringing", false)
                    .putString("pending_number", "")
                    .apply()

                if (lastState == TelephonyManager.EXTRA_STATE_RINGING && !sawOffhook) {
                    // Wait briefly for Android to commit the CallLog entry to distinguish missed vs rejected.
                    val pendingResult = goAsync()
                    Handler(Looper.getMainLooper()).postDelayed({
                        try {
                            val resolved = queryLatestCallLog(context, activeNumber)
                            val eventType = if (resolved.second == CallLog.Calls.REJECTED_TYPE) {
                                "rejectedCall"
                            } else {
                                "missedCall"
                            }
                            val number = resolved.first.ifEmpty { activeNumber }
                            if (number.isNotEmpty()) {
                                dispatchForEvent(context, eventType, number)
                            }
                        } finally {
                            pendingResult.finish()
                        }
                    }, 700L)
                } else if (lastState == TelephonyManager.EXTRA_STATE_OFFHOOK &&
                    direction == "outgoing" &&
                    activeNumber.isEmpty()
                ) {
                    val pendingResult = goAsync()
                    Handler(Looper.getMainLooper()).postDelayed({
                        try {
                            val resolved = queryLatestCallLog(context, "")
                            if (resolved.first.isNotEmpty() &&
                                resolved.second == CallLog.Calls.OUTGOING_TYPE
                            ) {
                                dispatchForEvent(context, "outgoingCall", resolved.first)
                            }
                        } finally {
                            pendingResult.finish()
                        }
                    }, 700L)
                }
            }
        }
    }

    @SuppressLint("MissingPermission")
    private fun queryLatestCallLog(context: Context, fallbackNumber: String): Pair<String, Int> {
        if (!isGranted(context, Manifest.permission.READ_CALL_LOG)) {
            return Pair(fallbackNumber, CallLog.Calls.MISSED_TYPE)
        }
        return try {
            context.contentResolver.query(
                CallLog.Calls.CONTENT_URI,
                arrayOf(CallLog.Calls.NUMBER, CallLog.Calls.TYPE),
                null,
                null,
                "${CallLog.Calls.DATE} DESC",
            )?.use { cursor ->
                if (cursor.moveToFirst()) {
                    val number = cursor.getString(0)?.trim() ?: fallbackNumber
                    val type = cursor.getInt(1)
                    Pair(number, type)
                } else {
                    Pair(fallbackNumber, CallLog.Calls.MISSED_TYPE)
                }
            } ?: Pair(fallbackNumber, CallLog.Calls.MISSED_TYPE)
        } catch (_: Exception) {
            Pair(fallbackNumber, CallLog.Calls.MISSED_TYPE)
        }
    }

    private fun dispatchForEvent(context: Context, eventType: String, rawNumber: String) {
        val number = rawNumber.trim()
        if (number.isEmpty() || LETTERS_REGEX.containsMatchIn(number)) {
            Log.d(TAG, "Skipped $eventType: empty or non-numeric number='$number'")
            return
        }
        val digits = number.filter { it.isDigit() }
        if (digits.length !in 7..15) {
            Log.d(TAG, "Skipped $eventType: invalid digit length ${digits.length}")
            return
        }

        val callPrefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val rulesJson = callPrefs.getString("call_rules_json", "[]") ?: "[]"
        val rules = JSONArray(rulesJson)
        var matchedReply: String? = null
        for (i in 0 until rules.length()) {
            val obj = rules.optJSONObject(i) ?: continue
            if (!obj.optBoolean("is_active", true)) continue
            val ruleEvent = obj.optString("event_type", "")
            val matches = ruleEvent == eventType ||
                (eventType == "missedCall" && ruleEvent == "unansweredCall")
            if (matches) {
                val msg = obj.optString("reply_message", "").trim()
                if (msg.isNotEmpty()) {
                    matchedReply = msg
                    break
                }
            }
        }
        val replyText = matchedReply ?: run {
            Log.d(TAG, "Skipped $eventType: no active SMS rule matched (rules=${rules.length()})")
            return
        }

        val nowMs = System.currentTimeMillis()
        val cooldownKey = "${eventType}_$digits"
        val cooldownMap = JSONObject(callPrefs.getString("cooldown_map", "{}") ?: "{}")
        val lastTs = cooldownMap.optLong(cooldownKey, 0L)
        if (nowMs - lastTs < 15 * 60 * 1000L) {
            Log.d(TAG, "Skipped $eventType: 15-min cooldown active for $cooldownKey")
            return
        }

        val smsPrefs = context.getSharedPreferences(SmsAutoReplyReceiver.PREFS_NAME, Context.MODE_PRIVATE)
        val todayKey = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date(nowMs))
        val monthKey = SimpleDateFormat("yyyy-MM", Locale.US).format(Date(nowMs))
        val dailyCount = if (smsPrefs.getString("daily_date", "") == todayKey) {
            smsPrefs.getInt("daily_count", 0)
        } else {
            0
        }
        val monthlyCount = if (smsPrefs.getString("monthly_date", "") == monthKey) {
            smsPrefs.getInt("monthly_count", 0)
        } else {
            0
        }
        val dailyLimit = smsPrefs.getInt("daily_limit", 100)
        val monthlyLimit = smsPrefs.getInt("monthly_limit", 500)
        if (dailyCount >= dailyLimit || monthlyCount >= monthlyLimit) {
            recordDiagnostic(context, "Skipped $eventType: daily/monthly limit reached ($dailyCount/$dailyLimit)")
            return
        }

        val selectedSubId = smsPrefs.getInt("selected_sim_subscription_id", -1)
        if (selectedSubId > 0 && !isSimActive(context, selectedSubId)) {
            recordDiagnostic(context, "Skipped $eventType: selected SIM $selectedSubId inactive")
            return
        }

        val smsManager = resolveSmsManager(context, selectedSubId) ?: run {
            recordDiagnostic(context, "Failed $eventType: SmsManager unavailable")
            return
        }
        val logId = UUID.randomUUID().toString()
        val sentIntent = PendingIntent.getBroadcast(
            context,
            logId.hashCode(),
            Intent(context, SmsAutoReplyReceiver::class.java).apply {
                action = SmsAutoReplyReceiver.ACTION_SMS_SENT
                putExtra("log_id", logId)
            },
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        try {
            val parts = smsManager.divideMessage(replyText)
            if (parts.size > 1) {
                val sentIntents = ArrayList<PendingIntent>(parts.size).apply {
                    repeat(parts.size) { add(sentIntent) }
                }
                smsManager.sendMultipartTextMessage(number, null, parts, sentIntents, null)
            } else {
                smsManager.sendTextMessage(number, null, replyText, sentIntent, null)
            }
            cooldownMap.put(cooldownKey, nowMs)
            callPrefs.edit().putString("cooldown_map", cooldownMap.toString()).apply()
            smsPrefs.edit()
                .putString("daily_date", todayKey)
                .putInt("daily_count", dailyCount + 1)
                .putString("monthly_date", monthKey)
                .putInt("monthly_count", monthlyCount + 1)
                .apply()
            recordDiagnostic(context, "Sent SMS for $eventType to $digits (subId=$selectedSubId)")
        } catch (e: Exception) {
            recordDiagnostic(context, "Failed $eventType: ${e.localizedMessage ?: e.javaClass.simpleName}")
        }
    }

    private fun recordDiagnostic(context: Context, message: String) {
        val ts = SimpleDateFormat("HH:mm:ss", Locale.US).format(Date())
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .edit()
            .putString("last_diagnostic", "[$ts] $message")
            .apply()
    }

    @SuppressLint("MissingPermission")
    private fun isSimActive(context: Context, subscriptionId: Int): Boolean {
        if (!isGranted(context, Manifest.permission.READ_PHONE_STATE)) return true
        val subMgr = context.getSystemService(Context.TELEPHONY_SUBSCRIPTION_SERVICE) as? SubscriptionManager
            ?: return false
        val activeList = subMgr.activeSubscriptionInfoList ?: return false
        return activeList.any { it.subscriptionId == subscriptionId }
    }

    private fun resolveSmsManager(context: Context, subscriptionId: Int): SmsManager? {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val base = context.getSystemService(SmsManager::class.java) ?: return null
            return if (subscriptionId > 0) base.createForSubscriptionId(subscriptionId) else base
        }
        @Suppress("DEPRECATION")
        return if (subscriptionId > 0) {
            SmsManager.getSmsManagerForSubscriptionId(subscriptionId)
        } else {
            SmsManager.getDefault()
        }
    }

    private fun isGranted(context: Context, permission: String): Boolean {
        return ContextCompat.checkSelfPermission(context, permission) ==
            PackageManager.PERMISSION_GRANTED
    }
}

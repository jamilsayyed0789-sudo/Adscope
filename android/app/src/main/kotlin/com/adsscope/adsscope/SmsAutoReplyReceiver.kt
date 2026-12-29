package com.adsscope.adsscope

import android.Manifest
import android.annotation.SuppressLint
import android.app.Activity
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.provider.Telephony
import android.telephony.SmsManager
import android.telephony.SubscriptionManager
import androidx.core.content.ContextCompat
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale
import java.util.UUID

/**
 * Background BroadcastReceiver for SIM-based incoming SMS detection and
 * local auto-reply execution even when the Flutter UI is closed.
 */
class SmsAutoReplyReceiver : BroadcastReceiver() {

    companion object {
        const val PREFS_NAME = "adsscope_sms_auto_reply"
        const val ACTION_SMS_SENT = "com.adsscope.adsscope.SMS_SENT_STATUS"
        const val ACTION_SMS_DELIVERED = "com.adsscope.adsscope.SMS_DELIVERED_STATUS"

        private val LETTERS_REGEX = Regex("[A-Za-z]")
        private val OTP_REGEX = Regex(
            """\b(otp|one[- ]time[- ]password|verification code|verify code|passcode|auth code|do not share|cvv|pin is)\b""",
            RegexOption.IGNORE_CASE,
        )
    }

    override fun onReceive(context: Context?, intent: Intent?) {
        if (context == null || intent == null) return

        when (intent.action) {
            Intent.ACTION_BOOT_COMPLETED -> {
                // Config remains persisted in SharedPreferences across device restarts.
                return
            }
            ACTION_SMS_SENT -> {
                val logId = intent.getStringExtra("log_id") ?: return
                val status = if (resultCode == Activity.RESULT_OK) "sent" else "failed"
                val reason = if (resultCode == Activity.RESULT_OK) null else "Carrier send error ($resultCode)"
                updateLocalLogStatus(context, logId, status, reason)
                return
            }
            ACTION_SMS_DELIVERED -> {
                val logId = intent.getStringExtra("log_id") ?: return
                if (resultCode == Activity.RESULT_OK) {
                    updateLocalLogStatus(context, logId, "delivered", null)
                }
                return
            }
            Telephony.Sms.Intents.SMS_RECEIVED_ACTION -> handleIncomingSms(context, intent)
        }
    }

    private fun handleIncomingSms(context: Context, intent: Intent) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        if (!prefs.getBoolean("auto_reply_enabled", false)) return

        if (ContextCompat.checkSelfPermission(context, Manifest.permission.RECEIVE_SMS) !=
            PackageManager.PERMISSION_GRANTED ||
            ContextCompat.checkSelfPermission(context, Manifest.permission.SEND_SMS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            return
        }

        val messages = Telephony.Sms.Intents.getMessagesFromIntent(intent) ?: return
        if (messages.isEmpty()) return

        val sender = messages[0].originatingAddress?.trim() ?: return
        val body = messages.joinToString(separator = "") { it.messageBody ?: "" }.trim()
        if (sender.isEmpty() || !isValidPhoneNumber(sender)) return
        if (isAutomatedOrOtp(sender, body)) return

        val nowMs = System.currentTimeMillis()
        val dedupeKey = "${sender}_${body.hashCode()}_${nowMs / 60000L}"
        if (prefs.getString("last_dedupe_key", "") == dedupeKey) return

        val lastReplyMapJson = prefs.getString("cooldown_map", "{}") ?: "{}"
        val cooldownMap = JSONObject(lastReplyMapJson)
        val lastSenderTs = cooldownMap.optLong(sender, 0L)
        if (nowMs - lastSenderTs < 30 * 60 * 1000L) {
            return
        }

        if (!isWithinWorkingHours(prefs)) return

        val todayKey = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date(nowMs))
        val monthKey = SimpleDateFormat("yyyy-MM", Locale.US).format(Date(nowMs))
        val dailyCount = if (prefs.getString("daily_date", "") == todayKey) {
            prefs.getInt("daily_count", 0)
        } else {
            0
        }
        val monthlyCount = if (prefs.getString("monthly_date", "") == monthKey) {
            prefs.getInt("monthly_count", 0)
        } else {
            0
        }

        val dailyLimit = prefs.getInt("daily_limit", 100)
        val monthlyLimit = prefs.getInt("monthly_limit", 500)
        if (dailyCount >= dailyLimit || monthlyCount >= monthlyLimit) return

        val replyText = resolveReplyText(prefs, body) ?: return
        val selectedSubId = prefs.getInt("selected_sim_subscription_id", -1)
        val selectedSimLabel = prefs.getString("selected_sim_label", "Default SIM") ?: "Default SIM"

        val logId = UUID.randomUUID().toString()
        if (selectedSubId > 0 && !isSimActive(context, selectedSubId)) {
            appendLocalLog(
                context = context,
                logId = logId,
                recipient = sender,
                message = replyText,
                simLabel = selectedSimLabel,
                status = "failed",
                failureReason = "Selected SIM is no longer active or has been removed.",
            )
            return
        }

        try {
            val smsManager = resolveSmsManager(context, selectedSubId) ?: run {
                appendLocalLog(
                    context = context,
                    logId = logId,
                    recipient = sender,
                    message = replyText,
                    simLabel = selectedSimLabel,
                    status = "failed",
                    failureReason = "SmsManager unavailable on this device.",
                )
                return
            }

            val sentIntent = PendingIntent.getBroadcast(
                context,
                logId.hashCode(),
                Intent(context, SmsAutoReplyReceiver::class.java).apply {
                    action = ACTION_SMS_SENT
                    putExtra("log_id", logId)
                },
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            val deliveredIntent = PendingIntent.getBroadcast(
                context,
                logId.hashCode() + 1,
                Intent(context, SmsAutoReplyReceiver::class.java).apply {
                    action = ACTION_SMS_DELIVERED
                    putExtra("log_id", logId)
                },
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )

            appendLocalLog(
                context = context,
                logId = logId,
                recipient = sender,
                message = replyText,
                simLabel = selectedSimLabel,
                status = "pending",
                failureReason = null,
            )

            val parts = smsManager.divideMessage(replyText)
            if (parts.size > 1) {
                val sentIntents = ArrayList<PendingIntent>(parts.size).apply {
                    repeat(parts.size) { add(sentIntent) }
                }
                val deliveredIntents = ArrayList<PendingIntent>(parts.size).apply {
                    repeat(parts.size) { add(deliveredIntent) }
                }
                smsManager.sendMultipartTextMessage(
                    sender,
                    null,
                    parts,
                    sentIntents,
                    deliveredIntents,
                )
            } else {
                smsManager.sendTextMessage(sender, null, replyText, sentIntent, deliveredIntent)
            }

            cooldownMap.put(sender, nowMs)
            prefs.edit()
                .putString("last_dedupe_key", dedupeKey)
                .putString("cooldown_map", cooldownMap.toString())
                .putString("daily_date", todayKey)
                .putInt("daily_count", dailyCount + 1)
                .putString("monthly_date", monthKey)
                .putInt("monthly_count", monthlyCount + 1)
                .apply()
        } catch (e: Exception) {
            updateLocalLogStatus(context, logId, "failed", e.localizedMessage ?: "Failed to send SMS")
        }
    }

    private fun isValidPhoneNumber(phone: String): Boolean {
        if (LETTERS_REGEX.containsMatchIn(phone)) return false
        val digits = phone.filter { it.isDigit() }
        return digits.length in 7..15
    }

    private fun isAutomatedOrOtp(sender: String, body: String): Boolean {
        if (LETTERS_REGEX.containsMatchIn(sender)) return true
        return OTP_REGEX.containsMatchIn(body)
    }

    private fun isWithinWorkingHours(prefs: android.content.SharedPreferences): Boolean {
        val cal = Calendar.getInstance()
        val dayOfWeek = cal.get(Calendar.DAY_OF_WEEK) // 1=Sun..7=Sat
        val activeDaysCsv = prefs.getString("active_days", "1,2,3,4,5,6,7") ?: "1,2,3,4,5,6,7"
        val activeDays = activeDaysCsv.split(",").mapNotNull { it.trim().toIntOrNull() }
        if (activeDays.isNotEmpty() && !activeDays.contains(dayOfWeek)) {
            return false
        }

        val startStr = prefs.getString("working_hours_start", "00:00") ?: "00:00"
        val endStr = prefs.getString("working_hours_end", "23:59") ?: "23:59"
        val startMin = parseMinutes(startStr) ?: return true
        val endMin = parseMinutes(endStr) ?: return true
        val nowMin = cal.get(Calendar.HOUR_OF_DAY) * 60 + cal.get(Calendar.MINUTE)
        return if (startMin <= endMin) {
            nowMin in startMin..endMin
        } else {
            nowMin >= startMin || nowMin <= endMin
        }
    }

    private fun parseMinutes(hhmm: String): Int? {
        val parts = hhmm.split(":")
        if (parts.size != 2) return null
        val h = parts[0].toIntOrNull() ?: return null
        val m = parts[1].toIntOrNull() ?: return null
        return h * 60 + m
    }

    private fun resolveReplyText(prefs: android.content.SharedPreferences, body: String): String? {
        val rulesJson = prefs.getString("keyword_rules_json", "[]") ?: "[]"
        val rules = JSONArray(rulesJson)
        for (i in 0 until rules.length()) {
            val obj = rules.optJSONObject(i) ?: continue
            if (!obj.optBoolean("is_active", true)) continue
            val keyword = obj.optString("keyword", "").trim()
            val reply = obj.optString("reply_message", "").trim()
            if (keyword.isNotEmpty() && reply.isNotEmpty() &&
                body.contains(keyword, ignoreCase = true)
            ) {
                return reply
            }
        }
        val defaultReply = prefs.getString("default_reply", "")?.trim() ?: ""
        return defaultReply.ifEmpty { null }
    }

    @SuppressLint("MissingPermission")
    private fun isSimActive(context: Context, subscriptionId: Int): Boolean {
        if (ContextCompat.checkSelfPermission(context, Manifest.permission.READ_PHONE_STATE) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            return true
        }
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

    private fun appendLocalLog(
        context: Context,
        logId: String,
        recipient: String,
        message: String,
        simLabel: String,
        status: String,
        failureReason: String?,
    ) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val arr = JSONArray(prefs.getString("local_logs_json", "[]") ?: "[]")
        val entry = JSONObject().apply {
            put("id", logId)
            put("recipient", recipient)
            put("message", message)
            put("sim_label", simLabel)
            put("status", status)
            put("failure_reason", failureReason ?: "")
            put("timestamp_ms", System.currentTimeMillis())
        }
        arr.put(entry)
        prefs.edit().putString("local_logs_json", arr.toString()).apply()
    }

    private fun updateLocalLogStatus(
        context: Context,
        logId: String,
        status: String,
        failureReason: String?,
    ) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val arr = JSONArray(prefs.getString("local_logs_json", "[]") ?: "[]")
        for (i in 0 until arr.length()) {
            val obj = arr.optJSONObject(i) ?: continue
            if (obj.optString("id") == logId) {
                obj.put("status", status)
                if (failureReason != null) {
                    obj.put("failure_reason", failureReason)
                }
                break
            }
        }
        prefs.edit().putString("local_logs_json", arr.toString()).apply()
    }
}

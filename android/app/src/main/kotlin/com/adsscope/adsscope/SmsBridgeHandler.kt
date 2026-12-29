package com.adsscope.adsscope

import android.Manifest
import android.app.Activity
import android.app.PendingIntent
import android.app.role.RoleManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import android.provider.Telephony
import android.telephony.SmsManager
import android.telephony.SubscriptionManager
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.json.JSONArray
import org.json.JSONObject
import java.util.UUID

/**
 * Bridges Flutter SMS automation controls to Android runtime permissions,
 * incoming SMS BroadcastReceiver events, and explicitly authorized device SMS.
 */
class SmsBridgeHandler(
    private val activity: Activity,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    companion object {
        private const val METHOD_CHANNEL = "com.adsscope.app/sms_methods"
        private const val EVENT_CHANNEL = "com.adsscope.app/sms_events"
        private const val SMS_PERMISSION_REQUEST_CODE = 4201
    }

    private val methodChannel = MethodChannel(messenger, METHOD_CHANNEL)
    private val eventChannel = EventChannel(messenger, EVENT_CHANNEL)

    private var pendingPermissionResult: MethodChannel.Result? = null
    private var pendingPermissionType: String? = null
    private var eventSink: EventChannel.EventSink? = null
    private var smsReceiver: BroadcastReceiver? = null

    init {
        methodChannel.setMethodCallHandler(this)
        eventChannel.setStreamHandler(this)
    }

    fun dispose() {
        methodChannel.setMethodCallHandler(null)
        eventChannel.setStreamHandler(null)
        unregisterReceiver()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "checkPermissions" -> result.success(currentPermissionsMap())
            "requestPermission" -> {
                val type = call.argument<String>("type") ?: ""
                handleRequestPermission(type, result)
            }
            "isDefaultSmsApp" -> result.success(checkDefaultSmsApp())
            "getAvailableSims" -> result.success(getAvailableSims())
            "syncAutoReplyConfig" -> handleSyncAutoReplyConfig(call, result)
            "openAppSettings" -> {
                val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                    data = Uri.fromParts("package", activity.packageName, null)
                }
                activity.startActivity(intent)
                result.success(true)
            }
            "sendDeviceSms" -> handleSendDeviceSms(call, result)
            else -> result.notImplemented()
        }
    }

    private fun currentPermissionsMap(): Map<String, String> {
        return mapOf(
            "receiveSms" to permissionState(Manifest.permission.RECEIVE_SMS),
            "sendSms" to permissionState(Manifest.permission.SEND_SMS),
            "readSms" to permissionState(Manifest.permission.READ_SMS),
            "readPhoneState" to permissionState(Manifest.permission.READ_PHONE_STATE),
            "backgroundExecution" to if (isIgnoringBatteryOptimizations()) {
                "granted"
            } else {
                "notGranted"
            },
        )
    }

    private fun permissionState(permission: String): String {
        val granted = ContextCompat.checkSelfPermission(activity, permission) ==
            PackageManager.PERMISSION_GRANTED
        return if (granted) "granted" else "notGranted"
    }

    private fun isIgnoringBatteryOptimizations(): Boolean {
        val pm = activity.getSystemService(Context.POWER_SERVICE) as? PowerManager
            ?: return false
        return pm.isIgnoringBatteryOptimizations(activity.packageName)
    }

    private fun checkDefaultSmsApp(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val roleManager = activity.getSystemService(RoleManager::class.java)
            if (roleManager != null && roleManager.isRoleAvailable(RoleManager.ROLE_SMS)) {
                return roleManager.isRoleHeld(RoleManager.ROLE_SMS)
            }
        }
        return Telephony.Sms.getDefaultSmsPackage(activity) == activity.packageName
    }

    private fun handleRequestPermission(type: String, result: MethodChannel.Result) {
        if (type == "backgroundExecution") {
            try {
                val intent = Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
                activity.startActivity(intent)
            } catch (_: Exception) {
                val fallback = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                    data = Uri.fromParts("package", activity.packageName, null)
                }
                activity.startActivity(fallback)
            }
            result.success(if (isIgnoringBatteryOptimizations()) "granted" else "notGranted")
            return
        }

        val manifestPerm = when (type) {
            "receiveSms" -> Manifest.permission.RECEIVE_SMS
            "sendSms" -> Manifest.permission.SEND_SMS
            "readSms" -> Manifest.permission.READ_SMS
            "readPhoneState" -> Manifest.permission.READ_PHONE_STATE
            else -> {
                result.error("INVALID_PERMISSION", "Unknown SMS permission type: $type", null)
                return
            }
        }

        if (ContextCompat.checkSelfPermission(activity, manifestPerm) ==
            PackageManager.PERMISSION_GRANTED
        ) {
            result.success("granted")
            return
        }

        pendingPermissionResult = result
        pendingPermissionType = type
        ActivityCompat.requestPermissions(
            activity,
            arrayOf(manifestPerm),
            SMS_PERMISSION_REQUEST_CODE,
        )
    }

    fun onRequestPermissionsResult(
        requestCode: Int,
        grantResults: IntArray,
    ): Boolean {
        if (requestCode != SMS_PERMISSION_REQUEST_CODE) return false
        val result = pendingPermissionResult
        pendingPermissionResult = null
        pendingPermissionType = null

        val granted = grantResults.isNotEmpty() &&
            grantResults[0] == PackageManager.PERMISSION_GRANTED
        result?.success(if (granted) "granted" else "notGranted")
        return true
    }

    private fun getAvailableSims(): List<Map<String, Any>> {
        if (ContextCompat.checkSelfPermission(activity, Manifest.permission.READ_PHONE_STATE) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            return emptyList()
        }
        val subMgr = activity.getSystemService(Context.TELEPHONY_SUBSCRIPTION_SERVICE) as? SubscriptionManager
            ?: return emptyList()
        val list = try {
            subMgr.activeSubscriptionInfoList ?: emptyList()
        } catch (_: SecurityException) {
            emptyList()
        }
        return list.map { info ->
            mapOf(
                "subscriptionId" to info.subscriptionId,
                "slotIndex" to info.simSlotIndex,
                "displayName" to (info.displayName?.toString() ?: "SIM ${info.simSlotIndex + 1}"),
                "carrierName" to (info.carrierName?.toString() ?: "Unknown Operator"),
                "isActive" to true,
            )
        }
    }

    private fun handleSyncAutoReplyConfig(call: MethodCall, result: MethodChannel.Result) {
        val prefs = activity.getSharedPreferences(
            SmsAutoReplyReceiver.PREFS_NAME,
            Context.MODE_PRIVATE,
        )
        val rulesList = call.argument<List<Map<String, Any>>>("keywordRules") ?: emptyList()
        val rulesJson = JSONArray()
        for (rule in rulesList) {
            rulesJson.put(JSONObject(rule))
        }

        prefs.edit()
            .putBoolean("auto_reply_enabled", call.argument<Boolean>("autoReplyEnabled") ?: false)
            .putString("default_reply", call.argument<String>("defaultReply") ?: "")
            .putInt("selected_sim_subscription_id", call.argument<Int>("selectedSimSubscriptionId") ?: -1)
            .putString("selected_sim_label", call.argument<String>("selectedSimLabel") ?: "Default SIM")
            .putInt("daily_limit", call.argument<Int>("dailyLimit") ?: 100)
            .putInt("monthly_limit", call.argument<Int>("monthlyLimit") ?: 500)
            .putString("working_hours_start", call.argument<String>("workingHoursStart") ?: "00:00")
            .putString("working_hours_end", call.argument<String>("workingHoursEnd") ?: "23:59")
            .putString("active_days", call.argument<String>("activeDays") ?: "1,2,3,4,5,6,7")
            .putString("keyword_rules_json", rulesJson.toString())
            .apply()
        result.success(true)
    }

    private fun handleSendDeviceSms(call: MethodCall, result: MethodChannel.Result) {
        val explicitlyAuthorized = call.argument<Boolean>("explicitlyAuthorized") ?: false
        val recipient = call.argument<String>("recipient")?.trim() ?: ""
        val message = call.argument<String>("message")?.trim() ?: ""
        val subscriptionId = call.argument<Int>("subscriptionId") ?: -1

        if (!explicitlyAuthorized) {
            result.error(
                "NOT_AUTHORIZED",
                "Device SMS sending requires explicit user authorization.",
                null,
            )
            return
        }

        if (ContextCompat.checkSelfPermission(activity, Manifest.permission.SEND_SMS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            result.error(
                "PERMISSION_DENIED",
                "SEND_SMS runtime permission has not been granted.",
                null,
            )
            return
        }

        if (recipient.isEmpty() || message.isEmpty()) {
            result.error("INVALID_ARGS", "Recipient and message are required.", null)
            return
        }

        if (subscriptionId > 0) {
            val activeSims = getAvailableSims()
            if (activeSims.isNotEmpty() && activeSims.none { it["subscriptionId"] == subscriptionId }) {
                result.error(
                    "SIM_UNAVAILABLE",
                    "Selected SIM is inactive or removed. Please select another SIM.",
                    null,
                )
                return
            }
        }

        try {
            val smsManager = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                val base = activity.getSystemService(SmsManager::class.java)
                if (subscriptionId > 0) base?.createForSubscriptionId(subscriptionId) else base
            } else {
                @Suppress("DEPRECATION")
                if (subscriptionId > 0) {
                    SmsManager.getSmsManagerForSubscriptionId(subscriptionId)
                } else {
                    SmsManager.getDefault()
                }
            }
            if (smsManager == null) {
                result.error("UNAVAILABLE", "SmsManager unavailable on this device.", null)
                return
            }
            val logId = UUID.randomUUID().toString()
            val sentIntent = PendingIntent.getBroadcast(
                activity,
                logId.hashCode(),
                Intent(activity, SmsAutoReplyReceiver::class.java).apply {
                    action = SmsAutoReplyReceiver.ACTION_SMS_SENT
                    putExtra("log_id", logId)
                },
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            val parts = smsManager.divideMessage(message)
            if (parts.size > 1) {
                val sentIntents = ArrayList<PendingIntent>(parts.size).apply {
                    repeat(parts.size) { add(sentIntent) }
                }
                smsManager.sendMultipartTextMessage(recipient, null, parts, sentIntents, null)
            } else {
                smsManager.sendTextMessage(recipient, null, message, sentIntent, null)
            }
            result.success(true)
        } catch (e: SecurityException) {
            result.error("PERMISSION_DENIED", e.localizedMessage, null)
        } catch (e: Exception) {
            result.error("SMS_SEND_FAILED", e.localizedMessage ?: "Failed to send SMS.", null)
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events
        registerReceiverIfPermitted()
    }

    override fun onCancel(arguments: Any?) {
        eventSink = null
        unregisterReceiver()
    }

    private fun registerReceiverIfPermitted() {
        if (smsReceiver != null) return
        if (ContextCompat.checkSelfPermission(activity, Manifest.permission.RECEIVE_SMS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            return
        }

        val receiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context?, intent: Intent?) {
                if (intent?.action != Telephony.Sms.Intents.SMS_RECEIVED_ACTION) return
                val messages = Telephony.Sms.Intents.getMessagesFromIntent(intent) ?: return
                if (messages.isEmpty()) return

                val sender = messages[0].originatingAddress ?: return
                val body = messages.joinToString(separator = "") { it.messageBody ?: "" }
                eventSink?.success(
                    mapOf(
                        "eventId" to UUID.randomUUID().toString(),
                        "sender" to sender,
                        "body" to body,
                        "timestampMs" to System.currentTimeMillis(),
                    ),
                )
            }
        }
        val filter = IntentFilter(Telephony.Sms.Intents.SMS_RECEIVED_ACTION)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            activity.registerReceiver(receiver, filter, Context.RECEIVER_EXPORTED)
        } else {
            activity.registerReceiver(receiver, filter)
        }
        smsReceiver = receiver
    }

    private fun unregisterReceiver() {
        val receiver = smsReceiver ?: return
        try {
            activity.unregisterReceiver(receiver)
        } catch (_: IllegalArgumentException) {
            // Already unregistered.
        }
        smsReceiver = null
    }
}

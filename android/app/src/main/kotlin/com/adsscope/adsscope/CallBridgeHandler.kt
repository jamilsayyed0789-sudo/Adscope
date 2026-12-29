package com.adsscope.adsscope

import android.Manifest
import android.app.Activity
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
import android.telecom.TelecomManager
import android.telephony.TelephonyManager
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
 * Bridges Flutter call automation controls to Android runtime permissions,
 * TelephonyManager call-state transitions, and Default Dialer checks.
 */
class CallBridgeHandler(
    private val activity: Activity,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler, EventChannel.StreamHandler {

    companion object {
        private const val METHOD_CHANNEL = "com.adsscope.app/call_methods"
        private const val EVENT_CHANNEL = "com.adsscope.app/call_events"
        private const val CALL_PERMISSION_REQUEST_CODE = 4202
    }

    private val methodChannel = MethodChannel(messenger, METHOD_CHANNEL)
    private val eventChannel = EventChannel(messenger, EVENT_CHANNEL)

    private var pendingPermissionResult: MethodChannel.Result? = null
    private var eventSink: EventChannel.EventSink? = null
    private var phoneStateReceiver: BroadcastReceiver? = null
    private var lastState: String = TelephonyManager.EXTRA_STATE_IDLE
    private var sawOffhookSinceRinging: Boolean = false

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
            "isDefaultDialerApp" -> result.success(checkDefaultDialerApp())
            "getCallAutoReplyConfig" -> result.success(handleGetCallAutoReplyConfig())
            "syncCallAutoReplyConfig" -> handleSyncCallAutoReplyConfig(call, result)
            else -> result.notImplemented()
        }
    }

    private fun handleGetCallAutoReplyConfig(): Map<String, Any>? {
        val prefs = activity.getSharedPreferences(
            CallAutoReplyReceiver.PREFS_NAME,
            Context.MODE_PRIVATE,
        )
        if (!prefs.contains("sms_sending_authorized")) return null
        return mapOf(
            "callAutomationEnabled" to prefs.getBoolean("call_automation_enabled", true),
            "smsSendingAuthorized" to prefs.getBoolean("sms_sending_authorized", false),
            "lastDiagnostic" to (prefs.getString("last_diagnostic", "") ?: ""),
        )
    }

    private fun handleSyncCallAutoReplyConfig(call: MethodCall, result: MethodChannel.Result) {
        val prefs = activity.getSharedPreferences(
            CallAutoReplyReceiver.PREFS_NAME,
            Context.MODE_PRIVATE,
        )
        val rulesList = call.argument<List<Map<String, Any>>>("rules") ?: emptyList()
        val rulesJson = JSONArray()
        for (rule in rulesList) {
            rulesJson.put(JSONObject(rule))
        }

        prefs.edit()
            .putBoolean("call_automation_enabled", call.argument<Boolean>("callAutomationEnabled") ?: false)
            .putBoolean("sms_sending_authorized", call.argument<Boolean>("smsSendingAuthorized") ?: false)
            .putString("call_rules_json", rulesJson.toString())
            .apply()
        result.success(true)
    }

    private fun currentPermissionsMap(): Map<String, Boolean> {
        return mapOf(
            "phoneState" to isGranted(Manifest.permission.READ_PHONE_STATE),
            "callLog" to isGranted(Manifest.permission.READ_CALL_LOG),
            "smsSending" to isGranted(Manifest.permission.SEND_SMS),
            "contacts" to isGranted(Manifest.permission.READ_CONTACTS),
            "notifications" to if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                isGranted(Manifest.permission.POST_NOTIFICATIONS)
            } else {
                true
            },
            "backgroundExecution" to isIgnoringBatteryOptimizations(),
        )
    }

    private fun isGranted(permission: String): Boolean {
        return ContextCompat.checkSelfPermission(activity, permission) ==
            PackageManager.PERMISSION_GRANTED
    }

    private fun isIgnoringBatteryOptimizations(): Boolean {
        val pm = activity.getSystemService(Context.POWER_SERVICE) as? PowerManager
            ?: return false
        return pm.isIgnoringBatteryOptimizations(activity.packageName)
    }

    private fun checkDefaultDialerApp(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val roleManager = activity.getSystemService(RoleManager::class.java)
            if (roleManager != null && roleManager.isRoleAvailable(RoleManager.ROLE_DIALER)) {
                return roleManager.isRoleHeld(RoleManager.ROLE_DIALER)
            }
        }
        val telecom = activity.getSystemService(Context.TELECOM_SERVICE) as? TelecomManager
        return telecom?.defaultDialerPackage == activity.packageName
    }

    private fun handleRequestPermission(type: String, result: MethodChannel.Result) {
        if (type == "backgroundExecution") {
            try {
                activity.startActivity(
                    Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS),
                )
            } catch (_: Exception) {
                val fallback = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                    data = Uri.fromParts("package", activity.packageName, null)
                }
                activity.startActivity(fallback)
            }
            result.success(isIgnoringBatteryOptimizations())
            return
        }

        val manifestPerm = when (type) {
            "phoneState" -> Manifest.permission.READ_PHONE_STATE
            "callLog" -> Manifest.permission.READ_CALL_LOG
            "smsSending" -> Manifest.permission.SEND_SMS
            "contacts" -> Manifest.permission.READ_CONTACTS
            "notifications" -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                Manifest.permission.POST_NOTIFICATIONS
            } else {
                result.success(true)
                return
            }
            else -> {
                result.error("INVALID_PERMISSION", "Unknown call permission type: $type", null)
                return
            }
        }

        if (isGranted(manifestPerm)) {
            result.success(true)
            return
        }

        pendingPermissionResult = result
        ActivityCompat.requestPermissions(
            activity,
            arrayOf(manifestPerm),
            CALL_PERMISSION_REQUEST_CODE,
        )
    }

    fun onRequestPermissionsResult(
        requestCode: Int,
        grantResults: IntArray,
    ): Boolean {
        if (requestCode != CALL_PERMISSION_REQUEST_CODE) return false
        val result = pendingPermissionResult
        pendingPermissionResult = null
        val granted = grantResults.isNotEmpty() &&
            grantResults[0] == PackageManager.PERMISSION_GRANTED
        result?.success(granted)
        return true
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
        if (phoneStateReceiver != null) return
        if (!isGranted(Manifest.permission.READ_PHONE_STATE)) return

        val receiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context?, intent: Intent?) {
                if (intent?.action != TelephonyManager.ACTION_PHONE_STATE_CHANGED) return
                val state = intent.getStringExtra(TelephonyManager.EXTRA_STATE) ?: return

                @Suppress("DEPRECATION")
                val incomingNumber = intent.getStringExtra(TelephonyManager.EXTRA_INCOMING_NUMBER) ?: ""

                when (state) {
                    TelephonyManager.EXTRA_STATE_RINGING -> {
                        sawOffhookSinceRinging = false
                        emitCallEvent("incomingCall", incomingNumber)
                    }
                    TelephonyManager.EXTRA_STATE_OFFHOOK -> {
                        if (lastState == TelephonyManager.EXTRA_STATE_IDLE) {
                            emitCallEvent("outgoingCall", incomingNumber)
                        }
                        sawOffhookSinceRinging = true
                    }
                    TelephonyManager.EXTRA_STATE_IDLE -> {
                        if (lastState == TelephonyManager.EXTRA_STATE_RINGING && !sawOffhookSinceRinging) {
                            // Standard TelephonyManager cannot reliably separate rejected vs missed
                            // without Default Dialer / CallScreeningService; emit missedCall.
                            emitCallEvent("missedCall", incomingNumber)
                        }
                        sawOffhookSinceRinging = false
                    }
                }
                lastState = state
            }
        }

        val filter = IntentFilter(TelephonyManager.ACTION_PHONE_STATE_CHANGED)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            activity.registerReceiver(receiver, filter, Context.RECEIVER_EXPORTED)
        } else {
            activity.registerReceiver(receiver, filter)
        }
        phoneStateReceiver = receiver
    }

    private fun emitCallEvent(eventType: String, phoneNumber: String) {
        eventSink?.success(
            mapOf(
                "eventId" to UUID.randomUUID().toString(),
                "eventType" to eventType,
                "phoneNumber" to phoneNumber,
                "timestampMs" to System.currentTimeMillis(),
            ),
        )
    }

    private fun unregisterReceiver() {
        val receiver = phoneStateReceiver ?: return
        try {
            activity.unregisterReceiver(receiver)
        } catch (_: IllegalArgumentException) {
            // Already unregistered.
        }
        phoneStateReceiver = null
    }
}

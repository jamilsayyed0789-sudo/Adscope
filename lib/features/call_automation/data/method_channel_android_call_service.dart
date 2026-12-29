import 'package:flutter/services.dart';

import '../domain/call_models.dart';
import 'android_call_service.dart';

/// Incoming call event delivered from Android Kotlin EventChannel.
class IncomingCallEvent {
  const IncomingCallEvent({
    required this.eventId,
    required this.phoneNumber,
    required this.eventType,
    required this.occurredAt,
    this.isExcludedContact = false,
  });

  final String eventId;
  final String phoneNumber;
  final CallEventType eventType;
  final DateTime occurredAt;
  final bool isExcludedContact;
}

/// Flutter-to-Kotlin MethodChannel & EventChannel bridge for Android call events.
class MethodChannelAndroidCallService
    implements AndroidCallEventService, CallResponseActionService {
  MethodChannelAndroidCallService({
    MethodChannel? methodChannel,
    EventChannel? eventChannel,
  })  : _methodChannel =
            methodChannel ?? const MethodChannel('com.adsscope.app/call_methods'),
        _eventChannel =
            eventChannel ?? const EventChannel('com.adsscope.app/call_events');

  final MethodChannel _methodChannel;
  final EventChannel _eventChannel;

  Map<CallPermissionType, bool> _cachedPermissions = const {
    CallPermissionType.phoneState: false,
    CallPermissionType.callLog: false,
    CallPermissionType.smsSending: false,
    CallPermissionType.contacts: false,
    CallPermissionType.notifications: false,
    CallPermissionType.backgroundExecution: false,
  };

  @override
  Future<Map<CallPermissionType, bool>> checkPermissions() async {
    try {
      final raw = await _methodChannel.invokeMapMethod<String, bool>(
        'checkPermissions',
      );
      if (raw == null) return _cachedPermissions;
      _cachedPermissions = {
        CallPermissionType.phoneState: raw['phoneState'] ?? false,
        CallPermissionType.callLog: raw['callLog'] ?? false,
        CallPermissionType.smsSending: raw['smsSending'] ?? false,
        CallPermissionType.contacts: raw['contacts'] ?? false,
        CallPermissionType.notifications: raw['notifications'] ?? false,
        CallPermissionType.backgroundExecution:
            raw['backgroundExecution'] ?? false,
      };
      return _cachedPermissions;
    } on MissingPluginException {
      return _cachedPermissions;
    } on PlatformException {
      return _cachedPermissions;
    }
  }

  @override
  Future<bool> requestPermission(CallPermissionType type) async {
    try {
      final granted = await _methodChannel.invokeMethod<bool>(
            'requestPermission',
            {'type': type.name},
          ) ??
          false;
      _cachedPermissions = {..._cachedPermissions, type: granted};
      return granted;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> isDefaultDialerApp() async {
    try {
      return (await _methodChannel.invokeMethod<bool>('isDefaultDialerApp')) ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<Map<String, dynamic>?> getCallAutoReplyConfig() async {
    try {
      final raw = await _methodChannel.invokeMapMethod<String, dynamic>(
        'getCallAutoReplyConfig',
      );
      if (raw == null) return null;
      return {
        'callAutomationEnabled': raw['callAutomationEnabled'] == true,
        'smsSendingAuthorized': raw['smsSendingAuthorized'] == true,
        'lastDiagnostic': raw['lastDiagnostic'] as String? ?? '',
      };
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<bool> syncCallAutoReplyConfig({
    required bool callAutomationEnabled,
    required bool smsSendingAuthorized,
    required List<CallAutomationRule> rules,
  }) async {
    try {
      final ok = await _methodChannel.invokeMethod<bool>(
        'syncCallAutoReplyConfig',
        {
          'callAutomationEnabled': callAutomationEnabled,
          'smsSendingAuthorized': smsSendingAuthorized,
          'rules': rules
              .where((r) => r.responseChannel == CallResponseChannel.smsReply)
              .map((r) => {
                    'event_type': r.eventType.name,
                    'reply_message': r.responseMessage,
                    'is_active': r.isActive,
                  })
              .toList(),
        },
      );
      return ok ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  Stream<IncomingCallEvent> get callEvents {
    return _eventChannel.receiveBroadcastStream().map((event) {
      final map = Map<String, dynamic>.from(event as Map);
      final typeRaw = map['eventType'] as String? ?? 'incomingCall';
      final eventType = CallEventType.values.firstWhere(
        (e) => e.name == typeRaw,
        orElse: () => CallEventType.incomingCall,
      );
      return IncomingCallEvent(
        eventId: map['eventId'] as String? ?? '',
        phoneNumber: map['phoneNumber'] as String? ?? '',
        eventType: eventType,
        occurredAt: DateTime.fromMillisecondsSinceEpoch(
          (map['timestampMs'] as int?) ?? DateTime.now().millisecondsSinceEpoch,
        ),
      );
    });
  }

  @override
  Future<bool> isActionEligible(CallResponseChannel channel) async {
    if (channel == CallResponseChannel.whatsappTemplate) {
      // Meta WhatsApp requires verified WABA connection, customer opt-in, and
      // an approved template outside the 24h service window.
      return false;
    }
    final perms = await checkPermissions();
    return perms[CallPermissionType.smsSending] ?? false;
  }

  @override
  List<String> getPlatformLimitations() {
    return const [
      'READ_PHONE_STATE detects ringing/offhook/idle transitions; READ_CALL_LOG is required on Android 9+ for caller numbers.',
      'Standard TelephonyManager cannot reliably distinguish Rejected vs Missed calls without the Default Dialer / CallScreeningService role.',
      'Background call detection is subject to Android 12+ restrictions and OEM battery optimizations (Xiaomi, Samsung, Oppo, Vivo).',
      'WhatsApp call follow-ups require official Meta Cloud API connection, customer opt-in, and an approved template.',
    ];
  }
}

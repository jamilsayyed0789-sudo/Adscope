import '../domain/call_models.dart';

/// Interface for future Android native call-state detection via MethodChannel / EventChannel.
abstract interface class AndroidCallEventService {
  Future<Map<CallPermissionType, bool>> checkPermissions();

  Future<bool> requestPermission(CallPermissionType type);

  Future<bool> isDefaultDialerApp();

  Future<Map<String, dynamic>?> getCallAutoReplyConfig();

  Future<bool> syncCallAutoReplyConfig({
    required bool callAutomationEnabled,
    required bool smsSendingAuthorized,
    required List<CallAutomationRule> rules,
  });

  List<String> getPlatformLimitations();
}

/// Interface for executing response actions after a call event.
abstract interface class CallResponseActionService {
  Future<bool> isActionEligible(CallResponseChannel channel);
}

/// Safe stub implementation until Kotlin BroadcastReceiver / Telecom integration.
/// Never sends real SMS or WhatsApp messages and starts permissions as not granted.
class StubAndroidCallService
    implements AndroidCallEventService, CallResponseActionService {
  final Map<CallPermissionType, bool> _permissions = {
    CallPermissionType.phoneState: false,
    CallPermissionType.callLog: false,
    CallPermissionType.smsSending: false,
    CallPermissionType.contacts: false,
    CallPermissionType.notifications: false,
    CallPermissionType.backgroundExecution: false,
  };

  @override
  Future<Map<CallPermissionType, bool>> checkPermissions() async {
    return Map<CallPermissionType, bool>.unmodifiable(_permissions);
  }

  @override
  Future<bool> requestPermission(CallPermissionType type) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    final next = !(_permissions[type] ?? false);
    _permissions[type] = next;
    return next;
  }

  @override
  Future<bool> isDefaultDialerApp() async => false;

  @override
  Future<Map<String, dynamic>?> getCallAutoReplyConfig() async => null;

  @override
  Future<bool> syncCallAutoReplyConfig({
    required bool callAutomationEnabled,
    required bool smsSendingAuthorized,
    required List<CallAutomationRule> rules,
  }) async =>
      true;

  @override
  Future<bool> isActionEligible(CallResponseChannel channel) async {
    if (channel == CallResponseChannel.whatsappTemplate) {
      // WhatsApp requires official Meta Business Platform connection,
      // customer opt-in, and an approved template outside the 24h window.
      return false;
    }
    return _permissions[CallPermissionType.smsSending] ?? false;
  }

  @override
  List<String> getPlatformLimitations() {
    return const [
      'Android 9+ requires READ_CALL_LOG alongside READ_PHONE_STATE to read caller numbers; Google Play strictly restricts Call Log and SMS permissions to default handlers or approved exceptions.',
      'Rejected vs. Missed vs. Unanswered call states vary across Android versions and OEM dialers and cannot be guaranteed on all devices.',
      'Outgoing call detection and background listeners may be throttled by OEM battery optimization unless a Foreground Service or exemption is active.',
      'WhatsApp follow-ups require Meta Business Platform approval, customer opt-in, and approved templates; they cannot auto-send to arbitrary callers.',
    ];
  }
}

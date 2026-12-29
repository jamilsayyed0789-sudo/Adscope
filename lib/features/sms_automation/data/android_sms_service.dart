import '../domain/sms_models.dart';
import 'sms_sender.dart';

/// Current grant status for an Android SMS permission.
enum AndroidPermissionState {
  notGranted,
  granted,
  restrictedByOs,
}

/// Incoming SMS broadcast payload delivered from Android Kotlin EventChannel.
class IncomingSmsEvent {
  const IncomingSmsEvent({
    required this.eventId,
    required this.sender,
    required this.body,
    required this.receivedAt,
  });

  final String eventId;
  final String sender;
  final String body;
  final DateTime receivedAt;
}

/// Service interface for Android native SMS integration.
///
/// Implementations must respect Android runtime permissions, Google Play
/// SMS/Call Log policy restrictions, and default SMS handler requirements.
abstract interface class AndroidSmsService {
  Future<Map<SmsPermissionType, AndroidPermissionState>> checkPermissions();

  Future<AndroidPermissionState> requestPermission(SmsPermissionType type);

  Future<bool> isDefaultSmsApp();

  Future<List<SimCardInfo>> getAvailableSims();

  Future<bool> syncAutoReplyConfig({
    required SmsAutoReplySettings settings,
    required List<SmsAutomationRule> rules,
  });

  Future<bool> openAppSettings();

  Stream<IncomingSmsEvent> get incomingSmsEvents;

  Future<SmsSendResult> sendDeviceSms({
    required String recipient,
    required String message,
    required bool explicitlyAuthorized,
    int? subscriptionId,
  });

  String getPlatformRestrictionNotice();
}

/// Safe stub implementation used in unit tests and non-Android hosts.
/// Never sends real SMS messages and does not assume permissions are granted.
class StubAndroidSmsService implements AndroidSmsService {
  StubAndroidSmsService({
    List<SimCardInfo>? availableSims,
  }) : _availableSims = availableSims ?? const [];

  List<SimCardInfo> _availableSims;

  void setAvailableSims(List<SimCardInfo> sims) {
    _availableSims = List<SimCardInfo>.from(sims);
  }

  final Map<SmsPermissionType, AndroidPermissionState> _states = {
    SmsPermissionType.receiveSms: AndroidPermissionState.notGranted,
    SmsPermissionType.sendSms: AndroidPermissionState.notGranted,
    SmsPermissionType.readSms: AndroidPermissionState.notGranted,
    SmsPermissionType.readPhoneState: AndroidPermissionState.notGranted,
    SmsPermissionType.backgroundExecution: AndroidPermissionState.notGranted,
  };

  @override
  Future<Map<SmsPermissionType, AndroidPermissionState>>
      checkPermissions() async {
    return Map<SmsPermissionType, AndroidPermissionState>.unmodifiable(_states);
  }

  @override
  Future<AndroidPermissionState> requestPermission(
    SmsPermissionType type,
  ) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    final next = _states[type] == AndroidPermissionState.granted
        ? AndroidPermissionState.notGranted
        : AndroidPermissionState.granted;
    _states[type] = next;
    return next;
  }

  @override
  Future<bool> isDefaultSmsApp() async => false;

  @override
  Future<List<SimCardInfo>> getAvailableSims() async =>
      List<SimCardInfo>.unmodifiable(_availableSims);

  @override
  Future<bool> syncAutoReplyConfig({
    required SmsAutoReplySettings settings,
    required List<SmsAutomationRule> rules,
  }) async =>
      true;

  @override
  Future<bool> openAppSettings() async => true;

  @override
  Stream<IncomingSmsEvent> get incomingSmsEvents =>
      const Stream<IncomingSmsEvent>.empty();

  @override
  Future<SmsSendResult> sendDeviceSms({
    required String recipient,
    required String message,
    required bool explicitlyAuthorized,
    int? subscriptionId,
  }) async {
    if (!explicitlyAuthorized ||
        _states[SmsPermissionType.sendSms] != AndroidPermissionState.granted) {
      return const SmsSendResult(
        success: false,
        status: SmsActivityStatus.failed,
        errorMessage: 'SEND_SMS permission not granted or not authorized.',
      );
    }
    if (subscriptionId != null &&
        subscriptionId > 0 &&
        !_availableSims.any((s) => s.subscriptionId == subscriptionId && s.isActive)) {
      return const SmsSendResult(
        success: false,
        status: SmsActivityStatus.failed,
        errorMessage: 'Selected SIM is inactive or removed.',
      );
    }
    return const SmsSendResult(
      success: false,
      status: SmsActivityStatus.pending,
      errorMessage: 'StubAndroidSmsService does not send real SMS.',
    );
  }

  @override
  String getPlatformRestrictionNotice() {
    return 'Android restricts SMS permissions (RECEIVE_SMS, SEND_SMS, READ_SMS) '
        'under Google Play policy and background execution limits. Device-based '
        'SMS sending requires explicit runtime consent and Play-compliant use.';
  }
}

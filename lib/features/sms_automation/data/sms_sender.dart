import '../domain/sms_models.dart';
import 'android_sms_service.dart';

/// Supported SMS dispatch models (neither paid model is auto-activated).
enum SmsSendMode {
  /// Safe default: evaluates rules and logs without dispatching real SMS.
  disabledPreview,

  /// Model A: Dispatches via customer's own Android SIM (carrier charges apply).
  customerDeviceSim,

  /// Model B: Dispatches via Adsscope's central SMS gateway (requires approval).
  centralGateway,
}

/// Outcome of an SMS send attempt.
class SmsSendResult {
  const SmsSendResult({
    required this.success,
    required this.status,
    this.errorMessage,
  });

  final bool success;
  final SmsActivityStatus status;
  final String? errorMessage;
}

/// Modular contract supporting both Android SIM and central gateway models.
abstract interface class SmsSender {
  SmsSendMode get mode;

  Future<SmsSendResult> sendReply({
    required String recipient,
    required String message,
    required bool explicitlyAuthorized,
    int? subscriptionId,
  });
}

/// Safe unactivated sender used until a sending model is explicitly enabled.
class PreviewOnlySmsSender implements SmsSender {
  @override
  SmsSendMode get mode => SmsSendMode.disabledPreview;

  @override
  Future<SmsSendResult> sendReply({
    required String recipient,
    required String message,
    required bool explicitlyAuthorized,
    int? subscriptionId,
  }) async {
    return const SmsSendResult(
      success: false,
      status: SmsActivityStatus.pending,
      errorMessage:
          'SMS sending is in preview mode. Enable SIM sending or connect a central gateway.',
    );
  }
}

/// Model A: Customer's own Android SIM via Kotlin MethodChannel.
class DeviceSimSmsSender implements SmsSender {
  DeviceSimSmsSender(this._androidSmsService);

  final AndroidSmsService _androidSmsService;

  @override
  SmsSendMode get mode => SmsSendMode.customerDeviceSim;

  @override
  Future<SmsSendResult> sendReply({
    required String recipient,
    required String message,
    required bool explicitlyAuthorized,
    int? subscriptionId,
  }) {
    return _androidSmsService.sendDeviceSms(
      recipient: recipient,
      message: message,
      explicitlyAuthorized: explicitlyAuthorized,
      subscriptionId: subscriptionId,
    );
  }
}

/// Model B: Central Adsscope SMS gateway placeholder (credentials stay on backend).
class CentralGatewaySmsSender implements SmsSender {
  @override
  SmsSendMode get mode => SmsSendMode.centralGateway;

  @override
  Future<SmsSendResult> sendReply({
    required String recipient,
    required String message,
    required bool explicitlyAuthorized,
    int? subscriptionId,
  }) async {
    return const SmsSendResult(
      success: false,
      status: SmsActivityStatus.failed,
      errorMessage:
          'Central Adsscope SMS gateway is not activated yet. Backend approval required.',
    );
  }
}

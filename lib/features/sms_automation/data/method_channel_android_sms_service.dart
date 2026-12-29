import 'package:flutter/services.dart';

import '../domain/sms_models.dart';
import 'android_sms_service.dart';
import 'sms_sender.dart';

/// Flutter-to-Kotlin MethodChannel & EventChannel bridge for Android SMS.
class MethodChannelAndroidSmsService implements AndroidSmsService {
  MethodChannelAndroidSmsService({
    MethodChannel? methodChannel,
    EventChannel? eventChannel,
  })  : _methodChannel =
            methodChannel ?? const MethodChannel('com.adsscope.app/sms_methods'),
        _eventChannel =
            eventChannel ?? const EventChannel('com.adsscope.app/sms_events');

  final MethodChannel _methodChannel;
  final EventChannel _eventChannel;

  @override
  Future<Map<SmsPermissionType, AndroidPermissionState>>
      checkPermissions() async {
    try {
      final raw = await _methodChannel.invokeMapMethod<String, String>(
        'checkPermissions',
      );
      if (raw == null) return _defaultDenied();
      return {
        SmsPermissionType.receiveSms: _parseState(raw['receiveSms']),
        SmsPermissionType.sendSms: _parseState(raw['sendSms']),
        SmsPermissionType.readSms: _parseState(raw['readSms']),
        SmsPermissionType.readPhoneState: _parseState(raw['readPhoneState']),
        SmsPermissionType.backgroundExecution:
            _parseState(raw['backgroundExecution']),
      };
    } on MissingPluginException {
      return _defaultDenied();
    } on PlatformException {
      return _defaultDenied();
    }
  }

  @override
  Future<AndroidPermissionState> requestPermission(
    SmsPermissionType type,
  ) async {
    try {
      final raw = await _methodChannel.invokeMethod<String>(
        'requestPermission',
        {'type': type.name},
      );
      return _parseState(raw);
    } on MissingPluginException {
      return AndroidPermissionState.notGranted;
    } on PlatformException {
      return AndroidPermissionState.notGranted;
    }
  }

  @override
  Future<bool> isDefaultSmsApp() async {
    try {
      return (await _methodChannel.invokeMethod<bool>('isDefaultSmsApp')) ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<List<SimCardInfo>> getAvailableSims() async {
    try {
      final raw = await _methodChannel.invokeListMethod<Map<dynamic, dynamic>>(
        'getAvailableSims',
      );
      if (raw == null) return const [];
      return raw
          .map((item) => SimCardInfo.fromMap(Map<String, dynamic>.from(item)))
          .toList();
    } on MissingPluginException {
      return const [];
    } on PlatformException {
      return const [];
    }
  }

  @override
  Future<bool> syncAutoReplyConfig({
    required SmsAutoReplySettings settings,
    required List<SmsAutomationRule> rules,
  }) async {
    try {
      final ok = await _methodChannel.invokeMethod<bool>('syncAutoReplyConfig', {
        'autoReplyEnabled': settings.autoReplyEnabled,
        'defaultReply': settings.defaultReply,
        'selectedSimSubscriptionId': settings.selectedSimSubscriptionId ?? -1,
        'selectedSimLabel': settings.selectedSimLabel ?? 'Default SIM',
        'dailyLimit': settings.dailyLimit,
        'monthlyLimit': settings.monthlyLimit,
        'workingHoursStart': settings.workingHoursStart,
        'workingHoursEnd': settings.workingHoursEnd,
        'activeDays': settings.activeDays.join(','),
        'keywordRules': rules
            .where((r) => r.triggerType == SmsTriggerType.keywordMatch)
            .map((r) => {
                  'keyword': r.keyword,
                  'reply_message': r.replyMessage,
                  'is_active': r.isActive,
                })
            .toList(),
      });
      return ok ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> openAppSettings() async {
    try {
      return (await _methodChannel.invokeMethod<bool>('openAppSettings')) ??
          false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Stream<IncomingSmsEvent> get incomingSmsEvents {
    return _eventChannel.receiveBroadcastStream().map((event) {
      final map = Map<String, dynamic>.from(event as Map);
      return IncomingSmsEvent(
        eventId: map['eventId'] as String? ?? '',
        sender: map['sender'] as String? ?? '',
        body: map['body'] as String? ?? '',
        receivedAt: DateTime.fromMillisecondsSinceEpoch(
          (map['timestampMs'] as int?) ?? DateTime.now().millisecondsSinceEpoch,
        ),
      );
    });
  }

  @override
  Future<SmsSendResult> sendDeviceSms({
    required String recipient,
    required String message,
    required bool explicitlyAuthorized,
    int? subscriptionId,
  }) async {
    if (!explicitlyAuthorized) {
      return const SmsSendResult(
        success: false,
        status: SmsActivityStatus.failed,
        errorMessage: 'Device SMS sending is not explicitly authorized.',
      );
    }
    try {
      final sent = await _methodChannel.invokeMethod<bool>('sendDeviceSms', {
        'recipient': recipient,
        'message': message,
        'explicitlyAuthorized': explicitlyAuthorized,
        'subscriptionId': ?subscriptionId,
      });
      return SmsSendResult(
        success: sent == true,
        status:
            sent == true ? SmsActivityStatus.successful : SmsActivityStatus.failed,
        errorMessage: sent == true ? null : 'Device SMS dispatch returned false.',
      );
    } on MissingPluginException {
      return const SmsSendResult(
        success: false,
        status: SmsActivityStatus.failed,
        errorMessage: 'Android SMS plugin unavailable on this platform.',
      );
    } on PlatformException catch (e) {
      return SmsSendResult(
        success: false,
        status: SmsActivityStatus.failed,
        errorMessage: e.message ?? e.code,
      );
    }
  }

  @override
  String getPlatformRestrictionNotice() {
    return 'Android restricts SMS permissions (RECEIVE_SMS, SEND_SMS, READ_SMS) '
        'under Google Play policy and OEM background limits. Permissions are '
        'requested only when you enable device SMS automation.';
  }

  AndroidPermissionState _parseState(String? raw) {
    return switch (raw) {
      'granted' => AndroidPermissionState.granted,
      'restrictedByOs' => AndroidPermissionState.restrictedByOs,
      _ => AndroidPermissionState.notGranted,
    };
  }

  Map<SmsPermissionType, AndroidPermissionState> _defaultDenied() => const {
        SmsPermissionType.receiveSms: AndroidPermissionState.notGranted,
        SmsPermissionType.sendSms: AndroidPermissionState.notGranted,
        SmsPermissionType.readSms: AndroidPermissionState.notGranted,
        SmsPermissionType.readPhoneState: AndroidPermissionState.notGranted,
        SmsPermissionType.backgroundExecution:
            AndroidPermissionState.notGranted,
      };
}

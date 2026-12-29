import 'package:flutter_test/flutter_test.dart';

import 'package:adsscope/features/sms_automation/data/android_sms_service.dart';
import 'package:adsscope/features/sms_automation/data/sms_repository.dart';
import 'package:adsscope/features/sms_automation/data/sms_sender.dart';
import 'package:adsscope/features/sms_automation/domain/sms_auto_reply_engine.dart';
import 'package:adsscope/features/sms_automation/domain/sms_models.dart';
import 'package:adsscope/features/sms_automation/presentation/sms_controller.dart';

class _MockAuthorizedSmsSender implements SmsSender {
  final List<String> sentTo = [];

  @override
  SmsSendMode get mode => SmsSendMode.customerDeviceSim;

  @override
  Future<SmsSendResult> sendReply({
    required String recipient,
    required String message,
    required bool explicitlyAuthorized,
    int? subscriptionId,
  }) async {
    if (!explicitlyAuthorized) {
      return const SmsSendResult(
        success: false,
        status: SmsActivityStatus.failed,
        errorMessage: 'Not explicitly authorized.',
      );
    }
    sentTo.add(recipient);
    return const SmsSendResult(
      success: true,
      status: SmsActivityStatus.successful,
    );
  }
}

void main() {
  group('SmsAutoReplyEngine & SmsController', () {
    test('creates, edits, toggles, and processes mock incoming SMS events',
        () async {
      final sender = _MockAuthorizedSmsSender();
      final controller = SmsController(
        repository: SampleSmsRepository(),
        androidSmsService: StubAndroidSmsService(),
        smsSender: sender,
      );
      await controller.load();
      controller.setDeviceSendingAuthorized(true);

      // Create SMS rule
      await controller.saveRule(
        const SmsAutomationRule(
          id: 'sms-custom-1',
          name: 'Closed Notice',
          description: 'Reply when closed',
          triggerType: SmsTriggerType.keywordMatch,
          keyword: 'CLOSED',
          replyMessage: 'Business is currently closed.',
          isActive: true,
        ),
      );
      expect(controller.rules.any((r) => r.id == 'sms-custom-1'), isTrue);

      // Edit SMS rule
      await controller.saveRule(
        const SmsAutomationRule(
          id: 'sms-custom-1',
          name: 'Closed Notice Updated',
          description: 'Reply when closed',
          triggerType: SmsTriggerType.keywordMatch,
          keyword: 'CLOSED',
          replyMessage: 'We will contact you shortly.',
          isActive: true,
        ),
      );
      expect(
        controller.rules.firstWhere((r) => r.id == 'sms-custom-1').name,
        'Closed Notice Updated',
      );

      // Process valid incoming SMS
      final now = DateTime(2026, 12, 19, 11, 0);
      final first = await controller.processIncomingSms(
        IncomingSmsEvent(
          eventId: 'evt-1',
          sender: '+919820451230',
          body: 'Hi, are you open?',
          receivedAt: now,
        ),
      );
      expect(first.outcome, SmsProcessingOutcome.replied);
      expect(sender.sentTo, ['+919820451230']);

      // Duplicate event ID is skipped
      final duplicate = await controller.processIncomingSms(
        IncomingSmsEvent(
          eventId: 'evt-1',
          sender: '+919820451230',
          body: 'Hi, are you open?',
          receivedAt: now.add(const Duration(seconds: 5)),
        ),
      );
      expect(duplicate.outcome, SmsProcessingOutcome.skippedDuplicateEvent);

      // Same sender within cooldown is skipped
      final cooldown = await controller.processIncomingSms(
        IncomingSmsEvent(
          eventId: 'evt-2',
          sender: '+919820451230',
          body: 'Hello again',
          receivedAt: now.add(const Duration(minutes: 5)),
        ),
      );
      expect(cooldown.outcome, SmsProcessingOutcome.skippedCooldown);

      // OTP & alphanumeric sender messages are never replied to
      final otpResult = await controller.processIncomingSms(
        IncomingSmsEvent(
          eventId: 'evt-otp',
          sender: '+919811122233',
          body: 'Your OTP is 482910. Do not share with anyone.',
          receivedAt: now,
        ),
      );
      expect(otpResult.outcome, SmsProcessingOutcome.skippedOtpOrAutomated);

      final bankResult = await controller.processIncomingSms(
        IncomingSmsEvent(
          eventId: 'evt-bank',
          sender: 'VM-HDFCBK',
          body: 'Rs 500 debited from account.',
          receivedAt: now,
        ),
      );
      expect(bankResult.outcome, SmsProcessingOutcome.skippedOtpOrAutomated);

      // Disable automation blocks processing
      controller.setSmsAutomationEnabled(false);
      final disabled = await controller.processIncomingSms(
        IncomingSmsEvent(
          eventId: 'evt-3',
          sender: '+919800011122',
          body: 'Price please',
          receivedAt: now,
        ),
      );
      expect(disabled.outcome, SmsProcessingOutcome.skippedDisabled);
    });

    test('permission denied logs failure without sending real SMS', () async {
      final stubAndroid = StubAndroidSmsService();
      final controller = SmsController(
        repository: SampleSmsRepository(),
        androidSmsService: stubAndroid,
        smsSender: DeviceSimSmsSender(stubAndroid),
      );
      await controller.load();
      controller.setDeviceSendingAuthorized(true);

      final beforeFailed = controller.stats.failedReplies;
      final res = await controller.processIncomingSms(
        IncomingSmsEvent(
          eventId: 'evt-perm-denied',
          sender: '+919833344455',
          body: 'Need info',
          receivedAt: DateTime(2026, 12, 19, 12, 0),
        ),
      );

      expect(res.outcome, SmsProcessingOutcome.failedDelivery);
      expect(controller.stats.failedReplies, beforeFailed + 1);
      expect(controller.logs.first.status, SmsActivityStatus.failed);
    });
  });
}

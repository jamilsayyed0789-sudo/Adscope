import 'package:flutter_test/flutter_test.dart';

import 'package:adsscope/features/call_automation/data/android_call_service.dart';
import 'package:adsscope/features/call_automation/data/call_repository.dart';
import 'package:adsscope/features/call_automation/data/method_channel_android_call_service.dart';
import 'package:adsscope/features/call_automation/domain/call_auto_reply_engine.dart';
import 'package:adsscope/features/call_automation/domain/call_models.dart';
import 'package:adsscope/features/call_automation/presentation/call_controller.dart';
import 'package:adsscope/features/sms_automation/data/android_sms_service.dart';
import 'package:adsscope/features/sms_automation/data/sms_sender.dart';
import 'package:adsscope/features/sms_automation/domain/sms_models.dart';

class _MockAuthorizedCallSmsSender implements SmsSender {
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
        errorMessage: 'SMS sending not authorized.',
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
  group('CallAutoReplyEngine & CallController', () {
    test(
        'processes missed, rejected, incoming, and outgoing call events with safety guards',
        () async {
      final sender = _MockAuthorizedCallSmsSender();
      final controller = CallController(
        repository: SampleCallRepository(),
        androidCallService: StubAndroidCallService(),
        smsSender: sender,
      );
      await controller.load();
      controller.setSmsSendingAuthorized(true);

      // Add incoming and outgoing rules
      await controller.saveRule(
        const CallAutomationRule(
          id: 'call-in',
          name: 'Incoming Greeting',
          eventType: CallEventType.incomingCall,
          responseChannel: CallResponseChannel.smsReply,
          responseMessage: 'Thanks for calling Sharma Electronics!',
          isActive: true,
        ),
      );
      await controller.saveRule(
        const CallAutomationRule(
          id: 'call-out',
          name: 'Outgoing Follow-up',
          eventType: CallEventType.outgoingCall,
          responseChannel: CallResponseChannel.smsReply,
          responseMessage: 'Here is our catalog link.',
          isActive: true,
        ),
      );

      final now = DateTime(2026, 12, 19, 14, 0);

      // 1. Missed call
      final missed = await controller.processCallEvent(
        IncomingCallEvent(
          eventId: 'c-1',
          phoneNumber: '+919820451230',
          eventType: CallEventType.missedCall,
          occurredAt: now,
        ),
      );
      expect(missed.outcome, CallProcessingOutcome.replied);

      // 2. Duplicate event ignored
      final dup = await controller.processCallEvent(
        IncomingCallEvent(
          eventId: 'c-1',
          phoneNumber: '+919820451230',
          eventType: CallEventType.missedCall,
          occurredAt: now.add(const Duration(seconds: 2)),
        ),
      );
      expect(dup.outcome, CallProcessingOutcome.skippedDuplicateEvent);

      // 3. Cooldown prevents repeated reply
      final cool = await controller.processCallEvent(
        IncomingCallEvent(
          eventId: 'c-2',
          phoneNumber: '+919820451230',
          eventType: CallEventType.rejectedCall,
          occurredAt: now.add(const Duration(minutes: 5)),
        ),
      );
      expect(cool.outcome, CallProcessingOutcome.skippedCooldown);

      // 4. Rejected, incoming, outgoing on distinct callers
      final rejected = await controller.processCallEvent(
        IncomingCallEvent(
          eventId: 'c-3',
          phoneNumber: '+919811122233',
          eventType: CallEventType.rejectedCall,
          occurredAt: now,
        ),
      );
      expect(rejected.outcome, CallProcessingOutcome.replied);

      final incoming = await controller.processCallEvent(
        IncomingCallEvent(
          eventId: 'c-4',
          phoneNumber: '+919811122244',
          eventType: CallEventType.incomingCall,
          occurredAt: now,
        ),
      );
      expect(incoming.outcome, CallProcessingOutcome.replied);

      final outgoing = await controller.processCallEvent(
        IncomingCallEvent(
          eventId: 'c-5',
          phoneNumber: '+919811122255',
          eventType: CallEventType.outgoingCall,
          occurredAt: now,
        ),
      );
      expect(outgoing.outcome, CallProcessingOutcome.replied);

      // 5. Emergency, short code, and excluded contacts blocked
      final emergency = await controller.processCallEvent(
        IncomingCallEvent(
          eventId: 'c-112',
          phoneNumber: '112',
          eventType: CallEventType.missedCall,
          occurredAt: now,
        ),
      );
      expect(emergency.outcome, CallProcessingOutcome.skippedRestrictedNumber);

      final excluded = await controller.processCallEvent(
        IncomingCallEvent(
          eventId: 'c-excl',
          phoneNumber: '+919899988877',
          eventType: CallEventType.missedCall,
          occurredAt: now,
          isExcludedContact: true,
        ),
      );
      expect(excluded.outcome, CallProcessingOutcome.skippedRestrictedNumber);

      // 6. Disabled call automation skips processing
      controller.setCallAutomationEnabled(false);
      final disabled = await controller.processCallEvent(
        IncomingCallEvent(
          eventId: 'c-disabled',
          phoneNumber: '+919877766655',
          eventType: CallEventType.missedCall,
          occurredAt: now,
        ),
      );
      expect(disabled.outcome, CallProcessingOutcome.skippedDisabled);
    });

    test('permission denied and ineligible WhatsApp log safely without sending',
        () async {
      final stubSms = StubAndroidSmsService();
      final controller = CallController(
        repository: SampleCallRepository(),
        androidCallService: StubAndroidCallService(),
        smsSender: DeviceSimSmsSender(stubSms),
      );
      await controller.load();
      controller.setSmsSendingAuthorized(true);

      // Permission denied for SMS
      final permDenied = await controller.processCallEvent(
        IncomingCallEvent(
          eventId: 'c-perm',
          phoneNumber: '+919812345678',
          eventType: CallEventType.missedCall,
          occurredAt: DateTime(2026, 12, 19, 15, 0),
        ),
      );
      expect(permDenied.outcome, CallProcessingOutcome.failedDelivery);
      expect(controller.history.first.status, CallHistoryStatus.failed);

      // WhatsApp template rule when ineligible logs skipped without sending
      await controller.saveRule(
        const CallAutomationRule(
          id: 'call-wa',
          name: 'Unanswered WA',
          eventType: CallEventType.unansweredCall,
          responseChannel: CallResponseChannel.whatsappTemplate,
          responseMessage: 'Template follow-up',
          isActive: true,
        ),
      );
      final waBlocked = await controller.processCallEvent(
        IncomingCallEvent(
          eventId: 'c-wa',
          phoneNumber: '+919812345679',
          eventType: CallEventType.unansweredCall,
          occurredAt: DateTime(2026, 12, 19, 15, 5),
        ),
        whatsappTemplateEligible: false,
      );
      expect(waBlocked.outcome, CallProcessingOutcome.skippedWhatsappNotEligible);
      expect(controller.history.first.status, CallHistoryStatus.skipped);
    });
  });
}

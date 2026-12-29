import 'package:adsscope/features/sms_automation/data/android_sms_service.dart';
import 'package:adsscope/features/sms_automation/data/sms_repository.dart';
import 'package:adsscope/features/sms_automation/data/sms_sender.dart';
import 'package:adsscope/features/sms_automation/domain/sms_auto_reply_engine.dart';
import 'package:adsscope/features/sms_automation/domain/sms_models.dart';
import 'package:adsscope/features/sms_automation/presentation/sim_sms_settings_screen.dart';
import 'package:adsscope/features/sms_automation/presentation/sms_controller.dart';
import 'package:adsscope/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _SuccessSimSender implements SmsSender {
  int? lastSubscriptionId;
  String? lastMessage;

  @override
  SmsSendMode get mode => SmsSendMode.customerDeviceSim;

  @override
  Future<SmsSendResult> sendReply({
    required String recipient,
    required String message,
    required bool explicitlyAuthorized,
    int? subscriptionId,
  }) async {
    lastSubscriptionId = subscriptionId;
    lastMessage = message;
    return const SmsSendResult(
      success: true,
      status: SmsActivityStatus.successful,
    );
  }
}

class _FailingSimSender implements SmsSender {
  @override
  SmsSendMode get mode => SmsSendMode.customerDeviceSim;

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
      errorMessage: 'Carrier send error',
    );
  }
}

void main() {
  const sim1 = SimCardInfo(
    subscriptionId: 101,
    slotIndex: 0,
    displayName: 'Personal',
    carrierName: 'Jio',
  );
  const sim2 = SimCardInfo(
    subscriptionId: 202,
    slotIndex: 1,
    displayName: 'Work',
    carrierName: 'Airtel',
  );

  group('Dual-SIM Detection & Removal', () {
    test('handles no SIM, single SIM, dual SIM, and SIM removal after config', () async {
      final stub = StubAndroidSmsService(availableSims: const []);
      final controller = SmsController(
        repository: SampleSmsRepository(),
        androidSmsService: stub,
      );
      await controller.load();
      expect(controller.availableSims, isEmpty);

      stub.setAvailableSims(const [sim1]);
      await controller.refreshSims();
      expect(controller.availableSims.length, 1);

      stub.setAvailableSims(const [sim1, sim2]);
      await controller.refreshSims();
      expect(controller.availableSims.length, 2);

      await controller.selectSim(sim2);
      expect(controller.settings.selectedSimSubscriptionId, 202);
      expect(controller.isSelectedSimMissing, isFalse);

      // Remove SIM 2 after selection (never silently switches to SIM 1)
      await controller.requestPermission(SmsPermissionType.readPhoneState);
      stub.setAvailableSims(const [sim1]);
      await controller.refreshSims();
      expect(controller.settings.selectedSimSubscriptionId, 202);
      expect(controller.isSelectedSimMissing, isTrue);

      await controller.requestPermission(SmsPermissionType.sendSms);
      final sendRes = await stub.sendDeviceSms(
        recipient: '+919820451230',
        message: 'Hello',
        explicitlyAuthorized: true,
        subscriptionId: 202,
      );
      expect(sendRes.success, isFalse);
      expect(sendRes.status, SmsActivityStatus.failed);
    });
  });

  group('Auto-Reply Engine Rules, Limits & Protections', () {
    final activeAt = DateTime(2026, 12, 19, 14, 0); // Saturday 14:00
    const settings = SmsAutoReplySettings(
      autoReplyEnabled: true,
      defaultReply: 'Default reply',
      selectedSimSubscriptionId: 202,
      selectedSimLabel: 'SIM 2 · Airtel (Work)',
      dailyLimit: 100,
      monthlyLimit: 500,
      workingHoursStart: '09:00',
      workingHoursEnd: '21:00',
      activeDays: [1, 2, 3, 4, 5, 6, 7],
    );

    const keywordRules = [
      SmsAutomationRule(
        id: 'r1',
        name: 'Price Rule',
        description: 'Price',
        triggerType: SmsTriggerType.keywordMatch,
        keyword: 'PRICE',
        replyMessage: 'Catalog link: https://example.com',
        isActive: true,
      ),
    ];

    test('enforces enabled/disabled, keyword, working hours, limits, duplicate, invalid, and failure', () async {
      final sender = _SuccessSimSender();
      final engine = SmsAutoReplyEngine(sender: sender);

      // Disabled
      final disabledRes = await engine.processIncomingSms(
        event: IncomingSmsEvent(
          eventId: 'e1',
          sender: '+919820451230',
          body: 'Hi',
          receivedAt: activeAt,
        ),
        rules: keywordRules,
        smsAutomationEnabled: true,
        explicitlyAuthorized: true,
        settings: settings.copyWith(autoReplyEnabled: false),
      );
      expect(disabledRes.outcome, SmsProcessingOutcome.skippedDisabled);

      // Invalid recipient
      final invalidRes = await engine.processIncomingSms(
        event: IncomingSmsEvent(
          eventId: 'e2',
          sender: '123',
          body: 'Hi',
          receivedAt: activeAt,
        ),
        rules: keywordRules,
        smsAutomationEnabled: true,
        explicitlyAuthorized: true,
        settings: settings,
      );
      expect(invalidRes.outcome, SmsProcessingOutcome.skippedInvalidRecipient);

      // Working hours restriction (23:00 outside 09:00-21:00)
      final offHoursRes = await engine.processIncomingSms(
        event: IncomingSmsEvent(
          eventId: 'e3',
          sender: '+919820451230',
          body: 'PRICE?',
          receivedAt: DateTime(2026, 12, 19, 23, 0),
        ),
        rules: keywordRules,
        smsAutomationEnabled: true,
        explicitlyAuthorized: true,
        settings: settings,
      );
      expect(offHoursRes.outcome, SmsProcessingOutcome.skippedWorkingHours);

      // Daily limit reached
      final dailyRes = await engine.processIncomingSms(
        event: IncomingSmsEvent(
          eventId: 'e4',
          sender: '+919820451230',
          body: 'PRICE?',
          receivedAt: activeAt,
        ),
        rules: keywordRules,
        smsAutomationEnabled: true,
        explicitlyAuthorized: true,
        settings: settings,
        dailyCount: 100,
      );
      expect(dailyRes.outcome, SmsProcessingOutcome.skippedDailyLimit);

      // Monthly limit reached
      final monthlyRes = await engine.processIncomingSms(
        event: IncomingSmsEvent(
          eventId: 'e5',
          sender: '+919820451230',
          body: 'PRICE?',
          receivedAt: activeAt,
        ),
        rules: keywordRules,
        smsAutomationEnabled: true,
        explicitlyAuthorized: true,
        settings: settings,
        monthlyCount: 500,
      );
      expect(monthlyRes.outcome, SmsProcessingOutcome.skippedMonthlyLimit);

      // Keyword match + selected SIM passed
      final okRes = await engine.processIncomingSms(
        event: IncomingSmsEvent(
          eventId: 'e6',
          sender: '+919820451230',
          body: 'What is the PRICE?',
          receivedAt: activeAt,
        ),
        rules: keywordRules,
        smsAutomationEnabled: true,
        explicitlyAuthorized: true,
        settings: settings,
      );
      expect(okRes.outcome, SmsProcessingOutcome.replied);
      expect(sender.lastSubscriptionId, 202);
      expect(sender.lastMessage, 'Catalog link: https://example.com');

      // Duplicate incoming event
      final dupRes = await engine.processIncomingSms(
        event: IncomingSmsEvent(
          eventId: 'e6',
          sender: '+919820451230',
          body: 'What is the PRICE?',
          receivedAt: activeAt,
        ),
        rules: keywordRules,
        smsAutomationEnabled: true,
        explicitlyAuthorized: true,
        settings: settings,
      );
      expect(dupRes.outcome, SmsProcessingOutcome.skippedDuplicateEvent);

      // Sending failure
      final failEngine = SmsAutoReplyEngine(sender: _FailingSimSender());
      final failRes = await failEngine.processIncomingSms(
        event: IncomingSmsEvent(
          eventId: 'e7',
          sender: '+919811122233',
          body: 'Hello',
          receivedAt: activeAt,
        ),
        rules: keywordRules,
        smsAutomationEnabled: true,
        explicitlyAuthorized: true,
        settings: settings,
      );
      expect(failRes.outcome, SmsProcessingOutcome.failedDelivery);
      expect(failRes.logEntry?.status, SmsActivityStatus.failed);
    });

    test('permission denied prevents device SMS send', () async {
      final stub = StubAndroidSmsService(availableSims: const [sim1]);
      final res = await stub.sendDeviceSms(
        recipient: '+919820451230',
        message: 'Test',
        explicitlyAuthorized: true,
        subscriptionId: 101,
      );
      expect(res.success, isFalse);
      expect(res.status, SmsActivityStatus.failed);
    });
  });

  group('SimSmsSettingsScreen UI', () {
    testWidgets('displays operator disclaimer, dual SIMs, and limits', (tester) async {
      final stub = StubAndroidSmsService(availableSims: const [sim1, sim2]);
      final controller = SmsController(
        repository: SampleSmsRepository(),
        androidSmsService: stub,
      );
      await tester.runAsync(() => controller.load());

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: SimSmsSettingsScreen(controller: controller),
        ),
      );

      expect(find.text('SMS Auto Reply'), findsOneWidget);
      expect(find.text('SIM 1 · Jio'), findsOneWidget);
      expect(find.text('SIM 2 · Airtel'), findsOneWidget);
      expect(
        find.text(SmsAutoReplySettings.operatorAllowanceDisclaimer),
        findsOneWidget,
      );
    });
  });
}

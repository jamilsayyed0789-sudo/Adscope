import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:adsscope/features/sms_automation/data/android_sms_service.dart';
import 'package:adsscope/features/sms_automation/domain/sms_models.dart';
import 'package:adsscope/features/sms_automation/presentation/sms_automation_list_screen.dart';
import 'package:adsscope/features/sms_automation/presentation/sms_controller.dart';
import 'package:adsscope/features/sms_automation/presentation/sms_dashboard_screen.dart';
import 'package:adsscope/features/sms_automation/presentation/sms_reply_editor_screen.dart';
import 'package:adsscope/theme/app_theme.dart';

void main() {
  group('SmsController & AndroidSmsService', () {
    test('loads sample rules, toggles, saves, deletes, and checks permissions',
        () async {
      final controller = SmsController();
      await controller.load();

      expect(controller.rules.length, 3);
      expect(controller.activeRulesCount, 2);
      expect(controller.stats.smsSent, 180);
      expect(controller.stats.remainingSms, 320);
      expect(
        controller.permissions[SmsPermissionType.receiveSms],
        AndroidPermissionState.notGranted,
      );

      // Toggle rule
      controller.toggleRule('sms-1', false);
      expect(controller.activeRulesCount, 1);

      // Create rule
      controller.saveRule(
        const SmsAutomationRule(
          id: 'sms-new',
          name: 'Weekend Promo',
          description: 'Send weekend discount code',
          triggerType: SmsTriggerType.keywordMatch,
          keyword: 'OFFER',
          replyMessage: 'Use code WEEKEND10 for 10% off!',
          isActive: true,
        ),
      );
      expect(controller.rules.length, 4);

      // Delete rule
      controller.deleteRule('sms-new');
      expect(controller.rules.length, 3);

      // Request permission via stub
      await controller.requestPermission(SmsPermissionType.receiveSms);
      expect(
        controller.permissions[SmsPermissionType.receiveSms],
        AndroidPermissionState.granted,
      );
    });
  });

  group('SMS Screens', () {
    testWidgets('SmsDashboardScreen renders metrics and rules', (
      WidgetTester tester,
    ) async {
      final controller = SmsController();
      await controller.load();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: SmsDashboardScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('SMS Automation'), findsOneWidget);
      expect(find.text('Total SMS Usage'), findsOneWidget);
      expect(find.text('Successful Replies'), findsOneWidget);
      expect(find.text('Failed Replies'), findsOneWidget);
      expect(find.text('Customer Welcome'), findsAtLeastNWidgets(1));
    });

    testWidgets('SmsReplyEditorScreen updates character count and preview', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: const SmsReplyEditorScreen(initialMessage: 'Hello'),
        ),
      );

      expect(find.text('5 / 160 · 1 SMS'), findsOneWidget);

      final longMsg = 'A' * 165;
      await tester.enterText(find.byType(TextFormField), longMsg);
      await tester.pump();

      expect(find.text('165 / 320 · 2 SMS'), findsOneWidget);
    });

    testWidgets('SmsAutomationListScreen deletes rule after confirmation', (
      WidgetTester tester,
    ) async {
      final controller = SmsController();
      await controller.load();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: SmsAutomationListScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Customer Welcome'), findsOneWidget);
      await tester.tap(find.text('Delete').first);
      await tester.pumpAndSettle();

      expect(find.text('Delete Automation'), findsOneWidget);
      await tester.tap(find.widgetWithText(ElevatedButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(find.text('Customer Welcome'), findsNothing);
    });
  });
}

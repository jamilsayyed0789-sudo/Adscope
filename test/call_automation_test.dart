import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:adsscope/features/call_automation/data/android_call_service.dart';
import 'package:adsscope/features/call_automation/domain/call_models.dart';
import 'package:adsscope/features/call_automation/presentation/call_controller.dart';
import 'package:adsscope/features/call_automation/presentation/call_dashboard_screen.dart';
import 'package:adsscope/features/call_automation/presentation/call_event_types_screen.dart';
import 'package:adsscope/features/call_automation/presentation/call_permissions_screen.dart';
import 'package:adsscope/features/call_automation/presentation/create_call_automation_screen.dart';
import 'package:adsscope/theme/app_theme.dart';

void main() {
  group('CallController & StubAndroidCallService', () {
    test('loads sample rules, manages CRUD, and respects Android limitations',
        () async {
      final service = StubAndroidCallService();
      final controller = CallController(androidCallService: service);
      await controller.load();

      expect(controller.rules.length, 3);
      expect(controller.activeRulesCount, 2);
      expect(controller.stats.totalCallEvents, 1250);
      expect(controller.stats.successfulActions, 840);
      expect(controller.stats.failedActions, 8);
      expect(controller.isDefaultDialer, isFalse);
      expect(controller.platformLimitations, isNotEmpty);
      expect(
        await service.isActionEligible(CallResponseChannel.whatsappTemplate),
        isFalse,
      );

      controller.toggleRule('call-1', false);
      expect(controller.activeRulesCount, 1);

      await controller.requestPermission(CallPermissionType.phoneState);
      expect(controller.permissions[CallPermissionType.phoneState], isTrue);
    });
  });

  group('Call Automation Screens', () {
    testWidgets('CallDashboardScreen renders metrics and rules', (
      WidgetTester tester,
    ) async {
      final controller = CallController();
      await controller.load();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: CallDashboardScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Call Automation'), findsOneWidget);
      expect(find.text('Total Call Events'), findsOneWidget);
      expect(find.text('Successful Actions'), findsOneWidget);
      expect(find.text('Failed Actions'), findsOneWidget);
      expect(find.text('Missed Customer Call'), findsOneWidget);
    });

    testWidgets('CallEventTypesScreen lists all 5 call event types', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: const CallEventTypesScreen(),
        ),
      );

      expect(find.text('Incoming Call'), findsOneWidget);
      expect(find.text('Missed Call'), findsOneWidget);
      expect(find.text('Rejected Call'), findsOneWidget);
      expect(find.text('Outgoing Call'), findsOneWidget);
      expect(find.text('Unanswered Call'), findsOneWidget);
    });

    testWidgets('CreateCallAutomationScreen saves rule and shows Meta warning',
        (WidgetTester tester) async {
      final controller = CallController();
      await controller.load();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: CreateCallAutomationScreen(
            controller: controller,
            initialEventType: CallEventType.missedCall,
          ),
        ),
      );

      await tester.ensureVisible(find.text('WhatsApp (Where Permitted)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('WhatsApp (Where Permitted)'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('WhatsApp responses require official WABA'),
        findsOneWidget,
      );

      await tester.ensureVisible(find.text('Save Automation'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save Automation'));
      await tester.pumpAndSettle();

      expect(controller.rules.length, 4);
    });

    testWidgets('CallPermissionsScreen shows platform notice and toggles perm',
        (WidgetTester tester) async {
      final controller = CallController();
      await controller.load();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: CallPermissionsScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Android Platform Notice'), findsOneWidget);
      expect(find.text('Phone State Access'), findsOneWidget);
      await tester.ensureVisible(find.text('Grant Permission').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Grant Permission').first);
      await tester.pumpAndSettle();

      expect(controller.permissions[CallPermissionType.phoneState], isTrue);
    });
  });
}

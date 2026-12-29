import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:adsscope/features/automations/data/automation_service.dart';
import 'package:adsscope/features/automations/domain/automation_rule_models.dart';
import 'package:adsscope/features/automations/presentation/automation_rule_builder_screen.dart';
import 'package:adsscope/features/automations/presentation/unified_automations_controller.dart';
import 'package:adsscope/theme/app_theme.dart';

void main() {
  group('RuleValidator', () {
    test('rejects empty name, mismatched trigger, empty response, missing keywords',
        () {
      final invalidName = RuleValidator.validate(
        automationName: 'A',
        channel: AutomationChannel.sms,
        triggerType: AutomationTriggerType.incomingSms,
        conditions: const {'match_mode': 'any'},
        responseContent: 'Hello',
      );
      expect(invalidName.isValid, isFalse);

      final mismatchedTrigger = RuleValidator.validate(
        automationName: 'SMS Rule',
        channel: AutomationChannel.sms,
        triggerType: AutomationTriggerType.missedCall,
        conditions: const {'match_mode': 'any'},
        responseContent: 'Hello',
      );
      expect(mismatchedTrigger.isValid, isFalse);

      final emptyResponse = RuleValidator.validate(
        automationName: 'SMS Rule',
        channel: AutomationChannel.sms,
        triggerType: AutomationTriggerType.incomingSms,
        conditions: const {'match_mode': 'any'},
        responseContent: '   ',
      );
      expect(emptyResponse.isValid, isFalse);

      final missingKeywords = RuleValidator.validate(
        automationName: 'Keyword Rule',
        channel: AutomationChannel.whatsapp,
        triggerType: AutomationTriggerType.incomingWhatsappMessage,
        conditions: const {'match_mode': 'keyword', 'keywords': <String>[]},
        responseContent: 'Price list attached.',
      );
      expect(missingKeywords.isValid, isFalse);
    });

    test('disabled automations and rules cannot execute', () {
      final auto = AutomationRecord(
        id: 'a1',
        userId: 'u1',
        businessId: 'b1',
        automationName: 'Missed Call Reply',
        automationType: AutomationChannel.call,
        isEnabled: false,
      );
      const rule = AutomationRuleRecord(
        id: 'r1',
        automationId: 'a1',
        triggerType: AutomationTriggerType.missedCall,
        conditions: {'match_mode': 'any'},
        responseType: AutomationResponseType.smsAutoReply,
        responseContent: 'Sorry we missed your call!',
        isEnabled: true,
      );
      expect(RuleValidator.canExecute(auto, rule), isFalse);
      expect(
        RuleValidator.canExecute(auto.copyWith(isEnabled: true), rule),
        isTrue,
      );
    });
  });

  group('Automation CRUD & Multiple Rules', () {
    test('creates, loads, edits, enables, disables, adds rules, and deletes',
        () async {
      final service = LocalAutomationService(userId: 'user-a');
      final controller = UnifiedAutomationsController(service: service);

      await controller.load();
      expect(controller.totalCount, 0);

      // Create automation
      final created = await controller.saveAutomation(
        automationName: 'Missed Call SMS',
        channel: AutomationChannel.call,
        description: 'Follow up on missed calls',
        isEnabled: true,
        triggerType: AutomationTriggerType.missedCall,
        conditions: const {'match_mode': 'any', 'cooldown_minutes': 30},
        responseType: AutomationResponseType.smsAutoReply,
        responseContent: 'We missed your call and will call back soon.',
      );
      expect(created, isTrue);
      expect(controller.totalCount, 1);
      expect(controller.activeCount, 1);

      final id = controller.allRules.first.id;

      // Edit automation
      final edited = await controller.saveAutomation(
        existingId: id,
        automationName: 'Missed Call SMS v2',
        channel: AutomationChannel.call,
        description: 'Updated description',
        isEnabled: true,
        triggerType: AutomationTriggerType.rejectedCall,
        conditions: const {'match_mode': 'any', 'cooldown_minutes': 15},
        responseType: AutomationResponseType.smsAutoReply,
        responseContent: 'Updated reply text.',
      );
      expect(edited, isTrue);
      expect(controller.allRules.first.name, 'Missed Call SMS v2');

      // Disable & Enable
      await controller.toggleRule(id, false);
      expect(controller.inactiveCount, 1);
      await controller.toggleRule(id, true);
      expect(controller.activeCount, 1);

      // Add second rule to same automation
      await service.addRule(
        automationId: id,
        channel: AutomationChannel.call,
        triggerType: AutomationTriggerType.incomingCall,
        conditions: const {'match_mode': 'any'},
        responseType: AutomationResponseType.smsAutoReply,
        responseContent: 'Second rule response',
      );
      await controller.load();
      expect(controller.allRecords.first.rules.length, 2);

      // User isolation check (separate user service has 0 items)
      final otherUserService = LocalAutomationService(userId: 'user-b');
      expect(await otherUserService.fetchAutomations(), isEmpty);

      // Delete automation
      await controller.deleteRule(id);
      expect(controller.totalCount, 0);
    });
  });

  group('AutomationRuleBuilderScreen', () {
    testWidgets('filters triggers by channel and saves valid automation',
        (WidgetTester tester) async {
      final service = LocalAutomationService();
      final controller = UnifiedAutomationsController(service: service);
      await controller.load();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: AutomationRuleBuilderScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to Call channel and verify Call triggers appear
      await tester.tap(find.text('Call'));
      await tester.pumpAndSettle();
      expect(find.text('Missed Call'), findsNothing); // inside closed dropdown
      expect(find.text('Incoming Call'), findsOneWidget);

      await tester.enterText(
        find.byType(TextFormField).at(0),
        'Incoming Call Welcome',
      );
      final responseField = find.byType(TextFormField).last;
      await tester.dragUntilVisible(
        responseField,
        find.byType(SingleChildScrollView),
        const Offset(0, -200),
      );
      await tester.enterText(responseField, 'Thanks for calling!');

      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -400),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Save Automation'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save Automation'));
      await tester.pumpAndSettle();

      expect(controller.totalCount, 1);
      expect(controller.allRules.first.name, 'Incoming Call Welcome');
    });
  });
}

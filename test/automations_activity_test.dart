import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:adsscope/features/activity_history/domain/activity_models.dart';
import 'package:adsscope/features/activity_history/presentation/activity_controller.dart';
import 'package:adsscope/features/activity_history/presentation/activity_details_screen.dart';
import 'package:adsscope/features/activity_history/presentation/activity_history_screen.dart';
import 'package:adsscope/features/automations/presentation/all_automations_screen.dart';
import 'package:adsscope/features/automations/presentation/unified_automations_controller.dart';
import 'package:adsscope/theme/app_theme.dart';

void main() {
  group('UnifiedAutomationsController', () {
    test('loads rules, filters by channel/status/search, toggles, and deletes',
        () async {
      final controller = UnifiedAutomationsController();
      await controller.load();

      expect(controller.totalCount, 5);
      expect(controller.activeCount, 3);
      expect(controller.inactiveCount, 1);
      expect(controller.failedCount, 1);

      controller.setFilter(AutomationFilterTab.sms);
      expect(controller.filteredRules.length, 1);

      controller.setFilter(AutomationFilterTab.all);
      controller.setSearchQuery('Missed Call');
      expect(controller.filteredRules.length, 1);

      controller.setSearchQuery('');
      controller.toggleRule('uni-1', false);
      expect(controller.activeCount, 2);

      controller.deleteRule('uni-1');
      expect(controller.totalCount, 4);
    });
  });

  group('ActivityController', () {
    test('filters by search, channel, status, date range, and sort order',
        () async {
      final controller = ActivityController();
      await controller.load();

      expect(controller.totalCount, 5);
      expect(controller.successCount, 3);
      expect(controller.failedCount, 2);

      // Sort oldest first
      controller.setSortOrder(ActivitySortOrder.oldestFirst);
      expect(controller.filteredRecords.first.eventId, 'EVT-9037');

      // Filter failed
      controller.setStatusFilter(ActivityExecutionStatus.failed);
      expect(controller.filteredRecords.length, 2);

      // Filter Today
      controller.setStatusFilter(null);
      controller.setDateRange(ActivityDateRange.today);
      expect(controller.filteredRecords.length, 3);

      // Search by masked number
      controller.setDateRange(ActivityDateRange.allTime);
      controller.setSearchQuery('98XXXXXX45');
      expect(controller.filteredRecords.length, 1);
      expect(controller.filteredRecords.first.eventId, 'EVT-9041');
    });
  });

  group('Automations & Activity Screens', () {
    testWidgets('AllAutomationsScreen renders rules and deletes with dialog',
        (WidgetTester tester) async {
      final controller = UnifiedAutomationsController();
      await controller.load();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(body: AllAutomationsScreen(controller: controller)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Total Rules'), findsOneWidget);
      expect(find.text('Customer Welcome'), findsOneWidget);

      await tester.ensureVisible(find.text('Delete').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete').first);
      await tester.pumpAndSettle();

      expect(find.text('Delete Automation'), findsOneWidget);
      await tester.tap(find.widgetWithText(ElevatedButton, 'Delete'));
      await tester.pumpAndSettle();

      expect(controller.totalCount, 4);
    });

    testWidgets('ActivityHistoryScreen & ActivityDetailsScreen render logs',
        (WidgetTester tester) async {
      final controller = ActivityController();
      await controller.load();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(body: ActivityHistoryScreen(controller: controller)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Total Events'), findsOneWidget);
      expect(find.text('SMS Auto-reply Sent'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: ActivityDetailsScreen(
            controller: controller,
            eventId: 'EVT-9038',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('EVT-9038'), findsOneWidget);
      expect(find.text('Failure Reason'), findsOneWidget);
      expect(
        find.text('Carrier delivery timeout (Error 302).'),
        findsOneWidget,
      );
    });
  });
}

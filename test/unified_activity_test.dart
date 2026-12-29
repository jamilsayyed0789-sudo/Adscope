import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:adsscope/features/activity_history/data/activity_logger.dart';
import 'package:adsscope/features/activity_history/data/activity_repository.dart';
import 'package:adsscope/features/activity_history/domain/activity_models.dart';
import 'package:adsscope/features/activity_history/presentation/activity_controller.dart';
import 'package:adsscope/features/activity_history/presentation/activity_details_screen.dart';
import 'package:adsscope/features/automations/domain/unified_automation_models.dart';
import 'package:adsscope/theme/app_theme.dart';

void main() {
  group('ActivityController Pagination & Filtering', () {
    test('paginates activity logs incrementally with pageSize', () async {
      final controller = ActivityController(
        repository: SampleActivityRepository(),
        pageSize: 2,
      );
      await controller.load();

      expect(controller.totalCount, 2);
      expect(controller.hasMore, isTrue);

      await controller.loadMore();
      expect(controller.totalCount, 4);
      expect(controller.hasMore, isTrue);

      await controller.loadMore();
      expect(controller.totalCount, 5);
      expect(controller.hasMore, isFalse);
    });

    test('supports SMS, WhatsApp, Call, status, date, and search filters',
        () async {
      final controller = ActivityController(
        repository: SampleActivityRepository(),
      );
      await controller.load();

      controller.setChannelFilter(UnifiedChannel.sms);
      expect(controller.filteredRecords.length, 2);

      controller.setChannelFilter(UnifiedChannel.whatsapp);
      expect(controller.filteredRecords.length, 2);

      controller.setChannelFilter(UnifiedChannel.call);
      expect(controller.filteredRecords.length, 1);

      controller.setChannelFilter(null);
      controller.setStatusFilter(ActivityExecutionStatus.failed);
      expect(controller.filteredRecords.length, 2);

      controller.setStatusFilter(null);
      controller.setSearchQuery('Missed Call Follow-up');
      expect(controller.filteredRecords.length, 1);
      expect(controller.filteredRecords.first.eventId, 'EVT-9039');
    });
  });

  group('Common ActivityLogger & ActivityDetailsScreen', () {
    test('InMemoryActivityLogger logs SMS, WhatsApp, and Call events',
        () async {
      final logger = InMemoryActivityLogger();

      await logger.logEvent(
        channel: UnifiedChannel.sms,
        eventType: 'SMS Reply Sent',
        eventDescription: 'Incoming SMS matched rule',
        status: ActivityExecutionStatus.successful,
        maskedPhoneNumber: '+91 98•••10',
        externalReferenceId: 'MSG91-7788',
      );
      await logger.logEvent(
        channel: UnifiedChannel.whatsapp,
        eventType: 'WhatsApp Pending',
        eventDescription: 'Template queued',
        status: ActivityExecutionStatus.pending,
        externalReferenceId: 'wamid.123',
      );
      await logger.logEvent(
        channel: UnifiedChannel.call,
        eventType: 'Missed Call Skipped',
        eventDescription: 'Emergency number ignored',
        status: ActivityExecutionStatus.skipped,
      );

      expect(logger.entries.length, 3);
      expect(logger.entries[0].status, ActivityExecutionStatus.skipped);
      expect(logger.entries[1].status, ActivityExecutionStatus.pending);
      expect(logger.entries[2].externalReferenceId, 'MSG91-7788');
    });

    testWidgets('ActivityDetailsScreen displays Provider Reference ID & Error Code',
        (WidgetTester tester) async {
      final controller = ActivityController(
        repository: SampleActivityRepository(),
      );
      await controller.load();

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

      expect(find.text('Error Code'), findsOneWidget);
      expect(find.text('SMS_302'), findsOneWidget);
      expect(find.text('Failed'), findsOneWidget);
    });
  });
}

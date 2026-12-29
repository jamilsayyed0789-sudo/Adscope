import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:adsscope/features/dashboard/data/dashboard_repository.dart';
import 'package:adsscope/features/dashboard/domain/dashboard_models.dart';
import 'package:adsscope/features/dashboard/presentation/dashboard_controller.dart';
import 'package:adsscope/features/dashboard/presentation/dashboard_screen.dart';
import 'package:adsscope/theme/app_theme.dart';

void main() {
  group('DashboardController', () {
    test('transitions through loading -> loaded, empty, and error states',
        () async {
      final controller = DashboardController(
        repository: SampleDashboardRepository(latency: Duration.zero),
      );

      expect(controller.state, DashboardViewState.loading);

      await controller.loadDashboard();
      expect(controller.state, DashboardViewState.loaded);
      expect(controller.data?.usage.smsQuota, 500);
      expect(controller.data?.usage.smsUsed, 180);
      expect(controller.data?.usage.smsRemaining, 320);
      expect(controller.data?.recentActivities.length, 5);

      controller.toggleChannel(AutomationChannelType.sms, false);
      expect(controller.data?.channels.first.isActive, isFalse);
      expect(controller.data?.channels.first.statusLabel, 'Paused');

      await controller.loadDashboard(simulateEmpty: true);
      expect(controller.state, DashboardViewState.empty);
      expect(controller.data, isNull);

      await controller.loadDashboard(simulateError: true);
      expect(controller.state, DashboardViewState.error);
      expect(controller.errorMessage, isNotNull);
    });
  });

  group('DashboardScreen', () {
    testWidgets(
      'renders Stitch dashboard sections, toggles, and navigation callbacks',
      (WidgetTester tester) async {
        final controller = DashboardController(
          repository: SampleDashboardRepository(latency: Duration.zero),
          userName: 'Rajesh Sharma',
          businessName: 'Sharma Electronics',
        );
        int? selectedTab;
        AutomationChannelType? openedChannel;
        var notificationsOpened = false;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: Scaffold(
              body: DashboardScreen(
                controller: controller,
                onSelectTab: (i) => selectedTab = i,
                onOpenChannel: (c) => openedChannel = c,
                onOpenNotifications: () => notificationsOpened = true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Header & Overview stats
        expect(find.text('Good Morning, Rajesh'), findsOneWidget);
        expect(find.text('Sharma Electronics'), findsOneWidget);
        expect(find.text('Active Automations'), findsOneWidget);
        expect(find.text('Messages Sent'), findsOneWidget);
        expect(find.text('Successful Replies'), findsOneWidget);
        expect(find.text('Failed Automations'), findsOneWidget);

        // Notification icon callback
        await tester.tap(find.byTooltip('Notifications'));
        expect(notificationsOpened, isTrue);

        final mainScrollable = find.byType(Scrollable).first;

        // Channel card Open SMS button
        await tester.scrollUntilVisible(
          find.text('Open SMS'),
          300,
          scrollable: mainScrollable,
        );
        await tester.ensureVisible(find.text('Open SMS'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Open SMS'));
        expect(openedChannel, AutomationChannelType.sms);

        // Monthly Usage & Upgrade Plan Banner
        await tester.scrollUntilVisible(
          find.text('180 / 500'),
          300,
          scrollable: mainScrollable,
        );
        expect(find.text('180 / 500'), findsOneWidget);
        expect(find.text('Replies sent (last 6 months)'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('Upgrade to Business Plan'),
          300,
          scrollable: mainScrollable,
        );
        await tester.ensureVisible(find.text('Upgrade to Business Plan'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Upgrade to Business Plan'));
        expect(selectedTab, 3);

        // Recent Activity View All -> Activity tab
        await tester.scrollUntilVisible(
          find.text('View All'),
          300,
          scrollable: mainScrollable,
        );
        await tester.ensureVisible(find.text('View All'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('View All'));
        expect(selectedTab, 2);
      },
    );
  });
}

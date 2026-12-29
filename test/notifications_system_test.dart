import 'package:adsscope/core/router/app_routes.dart';
import 'package:adsscope/features/dashboard/presentation/widgets/dashboard_header.dart';
import 'package:adsscope/features/notifications/data/notification_repository.dart';
import 'package:adsscope/features/notifications/data/push_notification_service.dart';
import 'package:adsscope/features/notifications/domain/notification_models.dart';
import 'package:adsscope/features/notifications/presentation/notifications_controller.dart';
import 'package:adsscope/features/notifications/presentation/notifications_screen.dart';
import 'package:adsscope/features/profile_settings/data/profile_repository.dart';
import 'package:adsscope/features/profile_settings/presentation/notification_settings_screen.dart';
import 'package:adsscope/features/profile_settings/presentation/profile_controller.dart';
import 'package:adsscope/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  List<AppNotification> sampleItems() => [
        AppNotification(
          id: 'n-1',
          userId: 'user-1',
          title: 'SMS Quota at 80%',
          message: 'You have used 400 of 500 monthly SMS credits.',
          type: NotificationType.smsQuota80,
          isRead: false,
          createdAt: DateTime.utc(2026, 12, 19, 10, 0),
        ),
        AppNotification(
          id: 'n-2',
          userId: 'user-1',
          title: 'Automation Executed',
          message: 'Missed Call SMS reply sent.',
          type: NotificationType.automationSuccess,
          isRead: true,
          createdAt: DateTime.utc(2026, 12, 19, 9, 0),
        ),
        AppNotification(
          id: 'n-3',
          userId: 'user-1',
          title: 'Payment Failed',
          message: 'Renewal payment failed. Please retry.',
          type: NotificationType.paymentFailed,
          isRead: false,
          createdAt: DateTime.utc(2026, 12, 19, 11, 0),
        ),
      ];

  group('NotificationsController & Repository', () {
    test('loads chronologically, marks read, marks all read, filters, and deletes',
        () async {
      final repo = SampleNotificationRepository(
        initialNotifications: sampleItems(),
      );
      final controller = NotificationsController(repository: repo);

      await controller.load();

      expect(controller.notifications.length, 3);
      expect(controller.notifications.first.id, 'n-3');
      expect(controller.unreadCount, 2);

      controller.setFilter(NotificationFilter.unread);
      expect(controller.filteredNotifications.length, 2);

      controller.setFilter(NotificationFilter.read);
      expect(controller.filteredNotifications.length, 1);

      controller.setFilter(NotificationFilter.all);
      await controller.markAsRead('n-1');
      expect(controller.unreadCount, 1);

      await controller.markAllAsRead();
      expect(controller.unreadCount, 0);

      await controller.deleteNotification('n-2');
      expect(controller.notifications.length, 2);
    });

    test('handles FCM token registration, refresh, foreground, background, tap, and logout cleanup',
        () async {
      final repo = SampleNotificationRepository(
        initialNotifications: sampleItems(),
      );
      final push = StubPushNotificationService(
        permissionGranted: true,
        initialToken: 'fcm-token-1',
      );
      final controller = NotificationsController(
        repository: repo,
        pushService: push,
      );

      final navigatedRoutes = <String>[];
      await controller.initializePush(onNavigate: navigatedRoutes.add);

      expect(controller.pushPermissionGranted, isTrue);
      expect(controller.currentToken, 'fcm-token-1');
      expect(repo.registeredTokens, contains('fcm-token-1'));

      push.emitTokenRefresh('fcm-token-2');
      await Future<void>.delayed(Duration.zero);
      expect(controller.currentToken, 'fcm-token-2');
      expect(repo.registeredTokens, contains('fcm-token-2'));

      push.emitForegroundMessage(
        const PushMessagePayload(
          title: 'WhatsApp Disconnected',
          body: 'Reconnect your Meta WABA.',
          type: NotificationType.whatsappAttention,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(controller.latestForegroundMessage?.title, 'WhatsApp Disconnected');

      push.emitBackgroundMessage(
        const PushMessagePayload(
          title: 'Security Alert',
          body: 'New sign-in detected.',
          type: NotificationType.securityAlert,
        ),
      );
      await Future<void>.delayed(Duration.zero);

      push.emitNotificationTap(
        const PushMessagePayload(
          title: 'WhatsApp Disconnected',
          body: 'Reconnect your Meta WABA.',
          type: NotificationType.whatsappAttention,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(navigatedRoutes, contains(AppRoutes.whatsappConnection));

      await controller.cleanupOnLogout();
      expect(controller.currentToken, isNull);
      expect(repo.registeredTokens, isNot(contains('fcm-token-2')));
      expect(controller.notifications, isEmpty);
    });
  });

  group('NotificationsScreen & DashboardHeader Badge', () {
    testWidgets('renders notifications, filters, mark all as read, and empty state',
        (tester) async {
      final repo = SampleNotificationRepository(
        initialNotifications: sampleItems(),
      );
      final controller = NotificationsController(repository: repo);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: NotificationsScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Payment Failed'), findsOneWidget);
      expect(find.text('Mark All as Read'), findsOneWidget);

      await tester.tap(find.text('Mark All as Read'));
      await tester.pumpAndSettle();
      expect(controller.unreadCount, 0);

      await tester.tap(find.text('Unread'));
      await tester.pumpAndSettle();
      expect(find.text('No Unread Notifications'), findsOneWidget);
    });

    testWidgets('DashboardHeader shows badge only when unreadNotificationCount > 0',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: DashboardHeader(
              userName: 'Rajesh Sharma',
              businessName: 'Sharma Electronics',
              onAvatarTap: () {},
              onNotificationsTap: () {},
              unreadNotificationCount: 4,
            ),
          ),
        ),
      );
      expect(find.text('4'), findsOneWidget);
    });
  });

  group('Notification Preferences & Security Alerts', () {
    testWidgets('ProfileController persists preferences and keeps securityAlerts enabled',
        (tester) async {
      final controller = ProfileController(
        repository: SampleProfileRepository(),
      );
      await controller.load();

      await controller.updateNotifications(
        controller.notifications.copyWith(
          smsAlerts: false,
          subscriptionNotifications: false,
        ),
      );
      expect(controller.notifications.smsAlerts, isFalse);
      expect(controller.notifications.subscriptionNotifications, isFalse);
      expect(controller.notifications.securityAlerts, isTrue);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: NotificationSettingsScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Security notifications'), findsOneWidget);
    });
  });
}

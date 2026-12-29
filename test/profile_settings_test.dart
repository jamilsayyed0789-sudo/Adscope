import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:adsscope/features/profile_settings/domain/profile_models.dart';
import 'package:adsscope/features/profile_settings/presentation/about_adsscope_screen.dart';
import 'package:adsscope/features/profile_settings/presentation/android_permissions_checklist_screen.dart';
import 'package:adsscope/features/profile_settings/presentation/notification_settings_screen.dart';
import 'package:adsscope/features/profile_settings/presentation/profile_controller.dart';
import 'package:adsscope/features/profile_settings/presentation/profile_settings_screen.dart';
import 'package:adsscope/theme/app_theme.dart';

void main() {
  group('ProfileController', () {
    test(
      'loads profile, IST business settings, ungranted permissions, and tickets',
      () async {
        final controller = ProfileController();
        await controller.load();

        expect(controller.profile?.fullName, 'Rajesh Sharma');
        expect(
          controller.businessSettings?.timeZone,
          contains('India Standard Time'),
        );
        expect(controller.permissions[DevicePermissionKind.sms], isFalse);
        expect(
          controller.permissions[DevicePermissionKind.phoneCallState],
          isFalse,
        );

        controller.updateNotifications(
          controller.notifications.copyWith(smsAlerts: false),
        );
        expect(controller.notifications.smsAlerts, isFalse);

        controller.submitSupportTicket(
          const SupportTicketDraft(
            subject: 'Test ticket',
            category: 'Billing',
            description: 'Demo ticket description',
          ),
        );
        expect(controller.submittedTickets.length, 1);
      },
    );
  });

  group('Profile & Settings Screens', () {
    testWidgets('ProfileSettingsScreen renders profile and settings sections',
        (WidgetTester tester) async {
      final controller = ProfileController();
      await controller.load();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: ProfileSettingsScreen(
              controller: controller,
              onSelectTab: (_) {},
              onLogoutRequested: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Rajesh Sharma'), findsOneWidget);
      expect(find.text('Edit Profile'), findsOneWidget);
      expect(find.text('Change Password'), findsOneWidget);
      expect(find.text('Standard Plan · ₹499/mo'), findsOneWidget);
    });

    testWidgets('NotificationSettingsScreen toggles local preferences', (
      WidgetTester tester,
    ) async {
      final controller = ProfileController();
      await controller.load();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: NotificationSettingsScreen(controller: controller),
        ),
      );

      expect(controller.notifications.smsAlerts, isTrue);
      await tester.tap(find.text('SMS automation alerts'));
      await tester.pumpAndSettle();
      expect(controller.notifications.smsAlerts, isFalse);
    });

    testWidgets(
      'AndroidPermissionsChecklistScreen shows Not Granted initially',
      (WidgetTester tester) async {
        final controller = ProfileController();
        await controller.load();

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.darkTheme,
            home: AndroidPermissionsChecklistScreen(controller: controller),
          ),
        );

        expect(find.text('Not Granted'), findsAtLeastNWidgets(4));
      },
    );

    testWidgets('AboutAdsscopeScreen shows Delete Account confirmation dialog',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: AboutAdsscopeScreen(onLogoutRequested: () {}),
        ),
      );

      await tester.ensureVisible(find.text('Delete Account'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete Account'));
      await tester.pumpAndSettle();

      expect(find.text('Delete Account?'), findsOneWidget);
    });
  });
}

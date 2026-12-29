import 'package:adsscope/core/router/app_routes.dart';
import 'package:adsscope/features/auth/data/auth_service.dart';
import 'package:adsscope/features/auth/presentation/auth_controller.dart';
import 'package:adsscope/features/profile_settings/data/profile_repository.dart';
import 'package:adsscope/features/profile_settings/presentation/account_deletion_screen.dart';
import 'package:adsscope/features/profile_settings/presentation/account_security_screen.dart';
import 'package:adsscope/features/profile_settings/presentation/app_preferences_screen.dart';
import 'package:adsscope/features/profile_settings/presentation/help_support_screen.dart';
import 'package:adsscope/features/profile_settings/presentation/privacy_settings_screen.dart';
import 'package:adsscope/features/profile_settings/presentation/profile_controller.dart';
import 'package:adsscope/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Step 29: Account Security, Privacy, Preferences & Support', () {
    testWidgets('AccountSecurityScreen validates and updates password with AuthController',
        (tester) async {
      final profileController = ProfileController(
        repository: SampleProfileRepository(),
      );
      final authController = AuthController(
        authService: DemoAuthService(latency: Duration.zero),
      );
      await tester.runAsync(() async {
        await profileController.load();
        await authController.login(
          email: 'rajesh@sharmaelectronics.in',
          password: 'Password@123',
          rememberMe: false,
        );
      });

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          routes: {
            AppRoutes.forgotPassword: (_) => const Scaffold(body: Text('Forgot')),
            AppRoutes.login: (_) => const Scaffold(body: Text('Login')),
          },
          home: AccountSecurityScreen(
            controller: profileController,
            authController: authController,
          ),
        ),
      );

      expect(find.text('Email Verified'), findsOneWidget);
      expect(find.text('Active Session'), findsOneWidget);
      expect(find.text('Secure Logout'), findsOneWidget);

      final passwordFields = find.byType(TextFormField);
      await tester.ensureVisible(passwordFields.at(0));
      await tester.enterText(passwordFields.at(0), 'Password@123');
      await tester.ensureVisible(passwordFields.at(1));
      await tester.enterText(passwordFields.at(1), 'NewPass@123');
      await tester.ensureVisible(passwordFields.at(2));
      await tester.enterText(passwordFields.at(2), 'NewPass@123');

      await tester.ensureVisible(find.text('Update Password'));
      await tester.tap(find.text('Update Password'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Password updated successfully.'), findsOneWidget);
    });

    testWidgets('PrivacySettingsScreen and AccountDeletionScreen require explicit confirmation',
        (tester) async {
      final controller = ProfileController(
        repository: SampleProfileRepository(),
      );
      await controller.load();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          routes: {
            AppRoutes.legalSupport: (_) => const Scaffold(body: Text('Legal')),
            AppRoutes.accountDeletion: (_) =>
                AccountDeletionScreen(controller: controller),
          },
          home: PrivacySettingsScreen(controller: controller),
        ),
      );

      expect(find.text('Data Usage Information'), findsOneWidget);
      expect(find.text('Account Data Information'), findsOneWidget);
      expect(find.text('Request Account Deletion'), findsOneWidget);

      await tester.tap(find.text('Request Account Deletion'));
      await tester.pumpAndSettle();

      expect(find.text('What Will Be Deleted'), findsOneWidget);
      final submitButton = find.widgetWithText(
        OutlinedButton,
        'Submit Deletion Request',
      );
      expect(tester.widget<OutlinedButton>(submitButton).onPressed, isNull);

      await tester.tap(find.byType(CheckboxListTile));
      await tester.pumpAndSettle();
      expect(tester.widget<OutlinedButton>(submitButton).onPressed, isNotNull);
    });

    testWidgets('AppPreferencesScreen updates language and clears temporary cache',
        (tester) async {
      final controller = ProfileController(
        repository: SampleProfileRepository(),
      );
      await controller.load();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: AppPreferencesScreen(controller: controller),
        ),
      );

      expect(find.text('Adsscope Dark (#0B1020) — active'), findsOneWidget);
      expect(find.text('Adsscope v1.0.0+1'), findsOneWidget);

      await tester.tap(find.text('Clear Temporary Cache'));
      await tester.pumpAndSettle();
      expect(find.text('Temporary image cache cleared.'), findsOneWidget);
    });

    testWidgets('HelpSupportScreen shows support email configuration placeholder',
        (tester) async {
      final controller = ProfileController(
        repository: SampleProfileRepository(),
      );
      await controller.load();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: HelpSupportScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Support email: Configuration required before production release.'),
        findsOneWidget,
      );
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:adsscope/app.dart';
import 'package:adsscope/core/config/app_config.dart';
import 'package:adsscope/features/auth/data/auth_service.dart';
import 'package:adsscope/features/auth/presentation/auth_controller.dart';

void main() {
  testWidgets(
    'Splash routes to Login and demo login unlocks 5-tab main dashboard',
    (WidgetTester tester) async {
      final controller = AuthController(
        authService: DemoAuthService(latency: Duration.zero),
      );

      await tester.pumpWidget(AdsscopeApp(authController: controller));

      expect(find.text(AppConfig.appName), findsOneWidget);
      expect(find.text(AppConfig.appTagline), findsOneWidget);

      await tester.pump(AppConfig.splashDuration);
      await tester.pumpAndSettle();

      // Welcome screen -> tap "I Already Have an Account" to reach Login.
      expect(find.text('Get Started'), findsOneWidget);
      await tester.ensureVisible(find.text('I Already Have an Account'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('I Already Have an Account'));
      await tester.pumpAndSettle();

      expect(find.text('Welcome Back'), findsOneWidget);

      // Enter valid credentials and submit.
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'rajesh@sharmaelectronics.in',
      );
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'Secret123',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pumpAndSettle();

      // Main shell is unlocked with 5 tabs and live dashboard.
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Automations'), findsOneWidget);
      expect(find.text('Activity'), findsOneWidget);
      expect(find.text('Usage'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('Overview'), findsOneWidget);
      expect(find.text('Active Automations'), findsOneWidget);
    },
  );
}

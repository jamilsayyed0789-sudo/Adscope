import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:adsscope/app.dart';
import 'package:adsscope/core/config/app_config.dart';
import 'package:adsscope/core/router/app_routes.dart';
import 'package:adsscope/core/utils/form_validators.dart';
import 'package:adsscope/features/auth/data/auth_service.dart';
import 'package:adsscope/features/auth/presentation/auth_controller.dart';

void main() {
  group('FormValidators', () {
    test('validates email and masks email correctly', () {
      expect(FormValidators.validateEmail(''), 'Email address is required');
      expect(FormValidators.validateEmail('bad-email'), 'Enter a valid email address');
      expect(FormValidators.validateEmail('user@example.com'), isNull);
      expect(FormValidators.maskEmail('rajesh@example.com'), 'ra***@example.com');
    });

    test('validates password strength and confirmation', () {
      expect(FormValidators.validatePassword('short'), isNotNull);
      expect(FormValidators.validatePassword('onlyletters'), isNotNull);
      expect(FormValidators.validatePassword('Pass1234'), isNull);
      expect(
        FormValidators.validateConfirmPassword('Mismatch1', 'Pass1234'),
        'Passwords do not match',
      );
      expect(
        FormValidators.validateConfirmPassword('Pass1234', 'Pass1234'),
        isNull,
      );
    });
  });

  group('Authentication UI & Navigation Flows', () {
    Future<AuthController> pumpToLogin(WidgetTester tester) async {
      final controller = AuthController(
        authService: DemoAuthService(latency: Duration.zero),
      );
      await tester.pumpWidget(AdsscopeApp(authController: controller));
      await tester.pump(AppConfig.splashDuration);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('I Already Have an Account'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('I Already Have an Account'));
      await tester.pumpAndSettle();
      return controller;
    }

    testWidgets('Login shows validation and demo error state', (
      WidgetTester tester,
    ) async {
      await pumpToLogin(tester);

      // Empty submit shows validation errors.
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pump();
      expect(find.text('Email address is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);

      // Demo error email triggers AuthErrorBanner.
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'error@adsscope.com',
      );
      await tester.enterText(find.byType(TextFormField).at(1), 'Pass1234');
      await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Demo sign-in failed'),
        findsOneWidget,
      );
    });

    testWidgets('Forgot password routes to reset confirmation and back to login',
        (WidgetTester tester) async {
      await pumpToLogin(tester);

      await tester.tap(find.text('Forgot Password?'));
      await tester.pumpAndSettle();
      expect(find.text('Send Reset Link'), findsOneWidget);

      await tester.enterText(
        find.byType(TextFormField).first,
        'rajesh@adsscope.com',
      );
      await tester.tap(find.widgetWithText(ElevatedButton, 'Send Reset Link'));
      await tester.pumpAndSettle();

      expect(find.text('Reset Link Sent'), findsOneWidget);
      expect(find.textContaining('ra***@adsscope.com'), findsOneWidget);

      await tester.ensureVisible(
        find.widgetWithText(ElevatedButton, 'Return to Login'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ElevatedButton, 'Return to Login'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome Back'), findsOneWidget);
    });

    testWidgets('Registration routes to Email Verification and back to Login',
        (WidgetTester tester) async {
      await pumpToLogin(tester);

      await tester.ensureVisible(find.text('Create Account'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create Account'));
      await tester.pumpAndSettle();
      expect(
        find.text('Set up your business automation workspace'),
        findsOneWidget,
      );

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Rajesh Sharma');
      await tester.enterText(fields.at(1), 'Sharma Electronics');
      await tester.enterText(fields.at(2), 'rajesh@sharma.in');
      await tester.enterText(fields.at(3), '+919876543210');
      await tester.enterText(fields.at(4), 'Secret123');
      await tester.enterText(fields.at(5), 'Secret123');

      final termsCheckbox = find.byType(Checkbox);
      await tester.ensureVisible(termsCheckbox);
      await tester.tap(termsCheckbox);
      await tester.pump();

      final createBtn = find.widgetWithText(ElevatedButton, 'Create Account');
      await tester.ensureVisible(createBtn);
      await tester.tap(createBtn);
      await tester.pumpAndSettle();

      expect(find.text('Pending Verification'), findsOneWidget);
      expect(find.textContaining('ra***@sharma.in'), findsOneWidget);

      await tester.tap(find.widgetWithText(ElevatedButton, 'Continue to Login'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome Back'), findsOneWidget);
    });

    testWidgets('Main shell route is protected when unauthenticated', (
      WidgetTester tester,
    ) async {
      await pumpToLogin(tester);

      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.pushNamed(AppRoutes.mainShell);
      await tester.pumpAndSettle();

      expect(find.text('Welcome Back'), findsOneWidget);
      expect(find.text('Home Dashboard Placeholder'), findsNothing);
    });
  });
}

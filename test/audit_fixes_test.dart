import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:adsscope/app.dart';
import 'package:adsscope/core/config/app_config.dart';
import 'package:adsscope/features/auth/presentation/phone_otp_login_screen.dart';
import 'package:adsscope/features/auth/presentation/registration_success_screen.dart';
import 'package:adsscope/features/onboarding/data/onboarding_persistence_service.dart';
import 'package:adsscope/features/onboarding/presentation/onboarding_controller.dart';
import 'package:adsscope/features/profile_settings/presentation/business_information_screen.dart';
import 'package:adsscope/features/profile_settings/presentation/profile_controller.dart';
import 'package:adsscope/features/subscription/presentation/billing_alerts_screen.dart';
import 'package:adsscope/features/subscription/presentation/plan_comparison_screen.dart';
import 'package:adsscope/features/subscription/presentation/subscription_controller.dart';
import 'package:adsscope/theme/app_theme.dart';

void main() {
  testWidgets('PhoneOtpLoginScreen and RegistrationSuccessScreen render cleanly',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: const PhoneOtpLoginScreen(),
      ),
    );
    expect(find.text('Sign in with Phone'), findsOneWidget);
    expect(find.text('Send OTP'), findsOneWidget);
    expect(find.text('Verify & Login'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: const RegistrationSuccessScreen(
          businessName: 'Sharma Electronics',
        ),
      ),
    );
    expect(find.text("You're All Set!"), findsOneWidget);
    expect(
      find.text('Sharma Electronics workspace created (Demo)'),
      findsOneWidget,
    );
  });

  testWidgets('BusinessInformationScreen does not overflow at 320px width',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = ProfileController();
    await controller.load();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: BusinessInformationScreen(controller: controller),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Business Settings'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('PlanComparisonScreen toggles Monthly and Annual pricing',
      (WidgetTester tester) async {
    final controller = SubscriptionController();
    await controller.load();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: PlanComparisonScreen(controller: controller),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('₹499 / month'), findsOneWidget);
    await tester.tap(find.text('Annual (Save 17%)'));
    await tester.pumpAndSettle();
    expect(find.text('₹4990 / year'), findsOneWidget);
  });

  testWidgets('BillingAlertsScreen filters alerts and marks all read',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: const BillingAlertsScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('75% SMS usage reached'), findsOneWidget);
    expect(find.text('Subscription renewal reminder'), findsOneWidget);

    await tester.tap(find.text('Billing'));
    await tester.pumpAndSettle();
    expect(find.text('75% SMS usage reached'), findsNothing);
    expect(find.text('Subscription renewal reminder'), findsOneWidget);

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Login navigates to PhoneOtpLoginScreen via Login with OTP',
      (WidgetTester tester) async {
    final onboardingController = OnboardingController(
      persistenceService: InMemoryOnboardingPersistenceService(
        initialCompleted: true,
      ),
    );

    await tester.pumpWidget(
      AdsscopeApp(
        onboardingController: onboardingController,
      ),
    );
    await tester.pump(AppConfig.splashDuration);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Login with OTP'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in with Phone'), findsOneWidget);
  });
}

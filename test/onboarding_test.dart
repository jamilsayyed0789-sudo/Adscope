import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:adsscope/app.dart';
import 'package:adsscope/core/config/app_config.dart';
import 'package:adsscope/features/onboarding/data/onboarding_persistence_service.dart';
import 'package:adsscope/features/onboarding/presentation/onboarding_controller.dart';

void main() {
  testWidgets(
    'Completes full onboarding wizard from Welcome through Setup Completion and First-Time Dashboard',
    (WidgetTester tester) async {
      final onboardingController = OnboardingController();

      await tester.pumpWidget(
        AdsscopeApp(onboardingController: onboardingController),
      );

      await tester.pump(AppConfig.splashDuration);
      await tester.pumpAndSettle();

      // Welcome Screen -> Get Started
      expect(find.text('Automate Customer Replies Effortlessly'), findsOneWidget);
      await tester.ensureVisible(find.text('Get Started'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      // Onboarding Slides (3 slides)
      expect(find.text('Automatic SMS Replies'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('WhatsApp Business Platform'), findsOneWidget);
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
      expect(find.text('Smart Call Follow-Ups'), findsOneWidget);
      await tester.tap(find.text('Set Up Business'));
      await tester.pumpAndSettle();

      // Step 1: Business Profile Setup
      expect(find.text('Set Up Your Business'), findsOneWidget);
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Sharma Electronics');
      await tester.enterText(fields.at(1), 'owner@sharma.in');
      await tester.enterText(fields.at(2), '+919876543210');
      await tester.ensureVisible(find.text('Continue'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Step 2: Select Channels
      expect(find.text('What Do You Want to Automate?'), findsOneWidget);
      await tester.ensureVisible(find.text('Continue'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Step 3: Permissions Intro (5 items, defaulting to Not Granted)
      expect(find.text("Let's Configure Your Device"), findsOneWidget);
      expect(find.text('SMS Access'), findsOneWidget);
      expect(find.text('Phone & Call-State Access'), findsOneWidget);
      expect(find.text('Notification Access'), findsOneWidget);
      expect(find.text('Contacts Access (Optional)'), findsOneWidget);
      expect(find.text('Background Activity Guidance'), findsOneWidget);
      expect(find.text('Not Granted'), findsWidgets);
      await tester.ensureVisible(find.text('Continue Setup'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue Setup'));
      await tester.pumpAndSettle();

      // Step 4: WhatsApp Setup (Pending Meta OAuth & Error states)
      expect(find.text('Connect WhatsApp Business'), findsWidgets);
      await tester.ensureVisible(find.text('Preview Error State'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Preview Error State'));
      await tester.pumpAndSettle();
      expect(find.text('Connection Error'), findsOneWidget);

      await tester.ensureVisible(find.text('Connect WhatsApp Business').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Connect WhatsApp Business').last);
      await tester.pumpAndSettle();
      expect(find.text('Pending Meta OAuth'), findsOneWidget);

      await tester.ensureVisible(find.text('Continue'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Step 5: SMS Config -> Complete Setup
      expect(find.text('Configure SMS Automation'), findsOneWidget);
      expect(find.text('500 SMS (Sample)'), findsOneWidget);
      expect(find.text('Message Preview'), findsOneWidget);
      await tester.ensureVisible(find.text('Complete Setup'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Complete Setup'));
      await tester.pumpAndSettle();

      // Setup Completion -> View Setup Checklist -> First-Time Dashboard
      expect(find.text("You're All Set!"), findsOneWidget);
      expect(onboardingController.setupCompleted, isTrue);
      expect(
        onboardingController.businessProfile.businessName,
        'Sharma Electronics',
      );
      await tester.ensureVisible(find.text('View Setup Checklist'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('View Setup Checklist'));
      await tester.pumpAndSettle();

      expect(find.text('Setup Checklist'), findsWidgets);
      expect(find.text('FIRST-TIME SETUP'), findsOneWidget);
      expect(find.text('Complete business profile'), findsOneWidget);
      expect(find.text('Configure SMS'), findsOneWidget);
      expect(find.text('Connect WhatsApp'), findsOneWidget);
      expect(find.text('Configure calls'), findsOneWidget);
      expect(find.text('Review permissions'), findsOneWidget);
      expect(find.text('Continue Setup Later'), findsOneWidget);
    },
  );

  testWidgets(
    'Splash routes directly to Login when onboarding is already completed',
    (WidgetTester tester) async {
      final onboardingController = OnboardingController(
        persistenceService: InMemoryOnboardingPersistenceService(
          initialCompleted: true,
        ),
      );

      await tester.pumpWidget(
        AdsscopeApp(onboardingController: onboardingController),
      );

      await tester.pump(AppConfig.splashDuration);
      await tester.pumpAndSettle();

      expect(find.text('Welcome Back'), findsOneWidget);
    },
  );
}

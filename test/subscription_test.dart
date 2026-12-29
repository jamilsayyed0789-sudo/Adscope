import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:adsscope/features/subscription/domain/subscription_models.dart';
import 'package:adsscope/features/subscription/presentation/payment_checkout_screen.dart';
import 'package:adsscope/features/subscription/presentation/plan_comparison_screen.dart';
import 'package:adsscope/features/subscription/presentation/subscription_controller.dart';
import 'package:adsscope/features/subscription/presentation/usage_plan_screen.dart';
import 'package:adsscope/theme/app_theme.dart';

void main() {
  group('SubscriptionController', () {
    test('loads provisional plans, calculates GST/coupon, and previews checkout',
        () async {
      final controller = SubscriptionController();
      await controller.load();

      expect(controller.plans.length, 3);
      expect(controller.plans[0].monthlyPriceInr, 299);
      expect(controller.plans[0].smsQuota, 100);
      expect(controller.plans[1].monthlyPriceInr, 499);
      expect(controller.plans[1].smsQuota, 500);
      expect(controller.plans[2].monthlyPriceInr, 799);
      expect(controller.plans[2].smsQuota, 1000);

      // Standard plan total: 499 + 18% GST = 588.82
      expect(controller.totalPayable, closeTo(588.82, 0.01));

      expect(controller.applyCoupon('SAVE50'), isTrue);
      expect(controller.discountAmount, 50.0);
      // (499 - 50) * 1.18 = 529.82
      expect(controller.totalPayable, closeTo(529.82, 0.01));

      await controller.submitCheckoutPreview();
      expect(controller.checkoutState, CheckoutResultState.successPreview);
    });
  });

  group('Subscription & Billing Screens', () {
    testWidgets('UsagePlanScreen renders subscription, SMS, WhatsApp, Call usage',
        (WidgetTester tester) async {
      final controller = SubscriptionController();
      await controller.load();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(body: UsagePlanScreen(controller: controller)),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('₹499 / month'), findsOneWidget);
      expect(find.text('SMS Quota (Standard)'), findsOneWidget);
      expect(find.text('WhatsApp Usage'), findsOneWidget);
      expect(find.text('Call Automation'), findsOneWidget);
    });

    testWidgets('PlanComparisonScreen renders Starter, Standard, Business plans',
        (WidgetTester tester) async {
      final controller = SubscriptionController();
      await controller.load();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: PlanComparisonScreen(controller: controller),
        ),
      );

      expect(find.text('₹299 / month'), findsOneWidget);
      expect(find.text('₹499 / month'), findsOneWidget);
      expect(find.text('₹799 / month'), findsOneWidget);
    });

    testWidgets('PaymentCheckoutScreen applies coupon and previews failure state',
        (WidgetTester tester) async {
      final controller = SubscriptionController();
      await controller.load();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: PaymentCheckoutScreen(controller: controller),
        ),
      );

      await tester.ensureVisible(find.text('Apply'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'SAVE50');
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();

      expect(find.text('Coupon (SAVE50)'), findsOneWidget);

      await tester.ensureVisible(find.text('Failure Preview'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Failure Preview'));
      await tester.pumpAndSettle();

      expect(find.text('Payment Could Not Be Completed'), findsOneWidget);
    });
  });
}

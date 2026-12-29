import 'package:adsscope/features/subscription/data/subscription_repository.dart';
import 'package:adsscope/features/subscription/domain/subscription_models.dart';
import 'package:adsscope/features/subscription/domain/usage_limit_guard.dart';
import 'package:adsscope/features/subscription/presentation/subscription_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SubscriptionController & SampleSubscriptionRepository', () {
    test('loads plans, active subscription, usage breakdown, and invoices', () async {
      final controller = SubscriptionController(
        repository: SampleSubscriptionRepository(),
      );

      await controller.load();

      expect(controller.plans.length, greaterThanOrEqualTo(3));
      expect(
        controller.plans.map((p) => p.tier),
        containsAll(<SubscriptionPlanTier>[
          SubscriptionPlanTier.starter,
          SubscriptionPlanTier.standard,
          SubscriptionPlanTier.business,
        ]),
      );
      expect(controller.activeSubscription, isNotNull);
      expect(controller.usage, isNotNull);
      expect(controller.invoices, isNotEmpty);
    });

    test('applies SAVE50 coupon and clears discount on invalid coupon', () async {
      final controller = SubscriptionController(
        repository: SampleSubscriptionRepository(),
      );
      await controller.load();

      final applied = controller.applyCoupon('SAVE50');
      expect(applied, isTrue);
      expect(controller.discountAmount, greaterThan(0));
      expect(controller.totalPayable, greaterThan(0));

      final cleared = controller.applyCoupon('INVALID');
      expect(cleared, isFalse);
      expect(controller.discountAmount, 0);
    });
  });

  group('UsageLimitGuard', () {
    final cycleStart = DateTime.utc(2026, 12, 1);
    final cycleEnd = DateTime.utc(2026, 12, 31, 23, 59, 59);
    final inCycle = DateTime.utc(2026, 12, 15, 10, 0);

    test('enforces monthly SMS limit and billing cycle boundaries', () {
      final guard = UsageLimitGuard();

      expect(
        guard.canConsumeSms(
          smsLimit: 100,
          smsUsed: 99,
          requestedQuantity: 1,
          cycleStart: cycleStart,
          cycleEnd: cycleEnd,
          at: inCycle,
        ),
        isTrue,
      );

      expect(
        guard.canConsumeSms(
          smsLimit: 100,
          smsUsed: 100,
          requestedQuantity: 1,
          cycleStart: cycleStart,
          cycleEnd: cycleEnd,
          at: inCycle,
        ),
        isFalse,
      );

      expect(
        guard.canConsumeSms(
          smsLimit: 100,
          smsUsed: 10,
          requestedQuantity: 1,
          cycleStart: cycleStart,
          cycleEnd: cycleEnd,
          at: DateTime.utc(2026, 11, 30, 23, 59),
        ),
        isFalse,
      );

      expect(
        guard.canConsumeSms(
          smsLimit: 100,
          smsUsed: 10,
          requestedQuantity: 1,
          cycleStart: cycleStart,
          cycleEnd: cycleEnd,
          at: DateTime.utc(2027, 1, 1, 0, 0),
        ),
        isFalse,
      );
    });

    test('prevents duplicate deductions using idempotencyKey', () {
      final guard = UsageLimitGuard();

      final first = guard.tryDeductSms(
        idempotencyKey: 'sms-evt-1',
        smsLimit: 100,
        smsUsed: 10,
        quantity: 1,
        cycleStart: cycleStart,
        cycleEnd: cycleEnd,
        at: inCycle,
        isDeliveryFailed: false,
      );
      expect(first, 11);

      final duplicate = guard.tryDeductSms(
        idempotencyKey: 'sms-evt-1',
        smsLimit: 100,
        smsUsed: 11,
        quantity: 1,
        cycleStart: cycleStart,
        cycleEnd: cycleEnd,
        at: inCycle,
        isDeliveryFailed: false,
      );
      expect(duplicate, isNull);
    });

    test('does not deduct for failed delivery unless providerConfirmedBillable is true', () {
      final guard = UsageLimitGuard();

      final failedUnbillable = guard.tryDeductSms(
        idempotencyKey: 'sms-fail-1',
        smsLimit: 100,
        smsUsed: 20,
        quantity: 1,
        cycleStart: cycleStart,
        cycleEnd: cycleEnd,
        at: inCycle,
        isDeliveryFailed: true,
      );
      expect(failedUnbillable, 20);

      final failedBillable = guard.tryDeductSms(
        idempotencyKey: 'sms-fail-2',
        smsLimit: 100,
        smsUsed: 20,
        quantity: 1,
        cycleStart: cycleStart,
        cycleEnd: cycleEnd,
        at: inCycle,
        isDeliveryFailed: true,
        providerConfirmedBillable: true,
      );
      expect(failedBillable, 21);
    });
  });

  group('AdminPlanAuthorization', () {
    test('allows only admin role to manage plans', () {
      expect(AdminPlanAuthorization.canManagePlans('admin'), isTrue);
      expect(AdminPlanAuthorization.canManagePlans('customer'), isFalse);
      expect(AdminPlanAuthorization.canManagePlans(''), isFalse);
    });
  });
}

import '../domain/subscription_models.dart';

/// Gateway-agnostic payment service contract for future Razorpay or approved
/// payment provider integration.
///
/// Implementations must never store raw card details locally and must verify
/// payment status server-side before updating subscription state.
abstract interface class PaymentService {
  Future<CheckoutResultState> startCheckoutPreview({
    required SubscriptionPlan plan,
    required PaymentMethodType method,
    required double totalPayableInr,
  });
}

/// Safe UI-only stub that never processes real charges.
class StubPaymentService implements PaymentService {
  @override
  Future<CheckoutResultState> startCheckoutPreview({
    required SubscriptionPlan plan,
    required PaymentMethodType method,
    required double totalPayableInr,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return CheckoutResultState.successPreview;
  }
}

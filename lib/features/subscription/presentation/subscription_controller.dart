import 'package:flutter/foundation.dart';

import '../data/payment_service.dart';
import '../data/subscription_repository.dart';
import '../domain/subscription_models.dart';

/// State controller for Subscription, Usage, Billing History, and Checkout UI.
class SubscriptionController extends ChangeNotifier {
  SubscriptionController({
    SubscriptionRepository? repository,
    PaymentService? paymentService,
  })  : _repository = repository ?? SampleSubscriptionRepository(),
        _paymentService = paymentService ?? StubPaymentService();

  final SubscriptionRepository _repository;
  final PaymentService _paymentService;

  bool _isLoading = true;
  List<SubscriptionPlan> _plans = const [];
  ActiveSubscription? _activeSubscription;
  ChannelUsageBreakdown? _usage;
  List<BillingInvoice> _invoices = const [];

  SubscriptionPlan? _selectedCheckoutPlan;
  PaymentMethodType _paymentMethod = PaymentMethodType.upi;
  String? _appliedCoupon;
  CheckoutResultState _checkoutState = CheckoutResultState.form;

  bool get isLoading => _isLoading;
  List<SubscriptionPlan> get plans => _plans;
  ActiveSubscription? get activeSubscription => _activeSubscription;
  ChannelUsageBreakdown? get usage => _usage;
  List<BillingInvoice> get invoices => _invoices;

  SubscriptionPlan get checkoutPlan =>
      _selectedCheckoutPlan ??
      _activeSubscription?.plan ??
      SampleSubscriptionRepository.samplePlans[1];
  PaymentMethodType get paymentMethod => _paymentMethod;
  String? get appliedCoupon => _appliedCoupon;
  CheckoutResultState get checkoutState => _checkoutState;

  double get discountAmount => _appliedCoupon == 'SAVE50' ? 50.0 : 0.0;
  double get taxableAmount =>
      (checkoutPlan.monthlyPriceInr - discountAmount).clamp(0.0, 999999.0);
  double get gstAmount => taxableAmount * 0.18;
  double get totalPayable => taxableAmount + gstAmount;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();

    _plans = await _repository.fetchPlans();
    _activeSubscription = await _repository.fetchActiveSubscription();
    _usage = await _repository.fetchUsageBreakdown();
    _invoices = await _repository.fetchInvoices();
    _selectedCheckoutPlan ??= _activeSubscription?.plan;

    _isLoading = false;
    notifyListeners();
  }

  void selectPlanForCheckout(SubscriptionPlan plan) {
    _selectedCheckoutPlan = plan;
    _checkoutState = CheckoutResultState.form;
    notifyListeners();
  }

  void setPaymentMethod(PaymentMethodType method) {
    _paymentMethod = method;
    notifyListeners();
  }

  bool applyCoupon(String code) {
    final normalized = code.trim().toUpperCase();
    if (normalized == 'SAVE50') {
      _appliedCoupon = normalized;
      notifyListeners();
      return true;
    }
    _appliedCoupon = null;
    notifyListeners();
    return false;
  }

  void setCheckoutPreviewState(CheckoutResultState state) {
    _checkoutState = state;
    notifyListeners();
  }

  Future<void> submitCheckoutPreview() async {
    _checkoutState = CheckoutResultState.processing;
    notifyListeners();
    _checkoutState = await _paymentService.startCheckoutPreview(
      plan: checkoutPlan,
      method: _paymentMethod,
      totalPayableInr: totalPayable,
    );
    notifyListeners();
  }

  BillingInvoice? findInvoice(String invoiceNumber) {
    for (final inv in _invoices) {
      if (inv.invoiceNumber == invoiceNumber) return inv;
    }
    return null;
  }
}

/// Provisional sample subscription plan tiers.
enum SubscriptionPlanTier { starter, standard, business }

/// Payment method options presented at checkout (UI only).
enum PaymentMethodType { upi, card, netBanking }

/// Invoice payment status.
enum InvoiceStatus { paid, pending, failed }

/// Interactive checkout preview state (no real payment processed).
enum CheckoutResultState { form, processing, successPreview, failurePreview }

/// Configurable sample subscription plan.
class SubscriptionPlan {
  const SubscriptionPlan({
    required this.tier,
    required this.name,
    required this.monthlyPriceInr,
    required this.smsQuota,
    required this.features,
    this.isPopular = false,
  });

  final SubscriptionPlanTier tier;
  final String name;
  final int monthlyPriceInr;
  final int smsQuota;
  final List<String> features;
  final bool isPopular;
}

/// Active subscription summary for the current user (sample data).
class ActiveSubscription {
  const ActiveSubscription({
    required this.plan,
    required this.statusLabel,
    required this.startDateLabel,
    required this.renewalDateLabel,
    required this.billingCycleLabel,
  });

  final SubscriptionPlan plan;
  final String statusLabel;
  final String startDateLabel;
  final String renewalDateLabel;
  final String billingCycleLabel;
}

/// Cross-channel usage overview (sample data).
class ChannelUsageBreakdown {
  const ChannelUsageBreakdown({
    required this.smsQuota,
    required this.smsUsed,
    required this.whatsappSent,
    required this.whatsappService,
    required this.whatsappUtility,
    required this.whatsappMarketing,
    required this.whatsappEstimatedCharges,
    required this.callEventsDetected,
    required this.callActiveRules,
  });

  final int smsQuota;
  final int smsUsed;
  final int whatsappSent;
  final int whatsappService;
  final int whatsappUtility;
  final int whatsappMarketing;
  final String whatsappEstimatedCharges;
  final int callEventsDetected;
  final int callActiveRules;

  int get smsRemaining => (smsQuota - smsUsed).clamp(0, smsQuota);
  double get smsProgress =>
      smsQuota <= 0 ? 0.0 : (smsUsed / smsQuota).clamp(0.0, 1.0);
}

/// Dummy invoice record for Billing History & Invoice Details.
class BillingInvoice {
  const BillingInvoice({
    required this.invoiceNumber,
    required this.dateLabel,
    required this.planName,
    required this.subtotalLabel,
    required this.taxLabel,
    required this.amountLabel,
    required this.status,
    required this.paymentMethodLabel,
  });

  final String invoiceNumber;
  final String dateLabel;
  final String planName;
  final String subtotalLabel;
  final String taxLabel;
  final String amountLabel;
  final InvoiceStatus status;
  final String paymentMethodLabel;
}

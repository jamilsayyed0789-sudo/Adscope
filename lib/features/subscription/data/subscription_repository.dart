import '../domain/subscription_models.dart';

/// Contract for subscription plans, usage breakdown, and billing invoices.
abstract interface class SubscriptionRepository {
  Future<List<SubscriptionPlan>> fetchPlans();
  Future<ActiveSubscription> fetchActiveSubscription();
  Future<ChannelUsageBreakdown> fetchUsageBreakdown();
  Future<List<BillingInvoice>> fetchInvoices();
}

/// Configurable sample data repository matching Stitch 8.1–8.7.
class SampleSubscriptionRepository implements SubscriptionRepository {
  static const List<SubscriptionPlan> samplePlans = [
    SubscriptionPlan(
      tier: SubscriptionPlanTier.starter,
      name: 'Starter',
      monthlyPriceInr: 299,
      smsQuota: 100,
      features: [
        '100 SMS / month (provisional)',
        'Up to 3 active automation rules',
        'Basic activity history',
      ],
    ),
    SubscriptionPlan(
      tier: SubscriptionPlanTier.standard,
      name: 'Standard',
      monthlyPriceInr: 499,
      smsQuota: 500,
      isPopular: true,
      features: [
        '500 SMS / month (provisional)',
        'WhatsApp & Call automation rules',
        'Full activity logs & usage alerts',
      ],
    ),
    SubscriptionPlan(
      tier: SubscriptionPlanTier.business,
      name: 'Business',
      monthlyPriceInr: 799,
      smsQuota: 1000,
      features: [
        '1,000 SMS / month (provisional)',
        'Unlimited automation rules',
        'Priority support & billing exports',
      ],
    ),
  ];

  @override
  Future<List<SubscriptionPlan>> fetchPlans() async => samplePlans;

  @override
  Future<ActiveSubscription> fetchActiveSubscription() async {
    return ActiveSubscription(
      plan: samplePlans[1], // Standard
      statusLabel: 'Active (Sample)',
      startDateLabel: '01 Dec 2026',
      renewalDateLabel: '01 Jan 2027',
      billingCycleLabel: 'Monthly Auto-Renew',
    );
  }

  @override
  Future<ChannelUsageBreakdown> fetchUsageBreakdown() async {
    return const ChannelUsageBreakdown(
      smsQuota: 500,
      smsUsed: 180,
      whatsappSent: 1280,
      whatsappService: 640,
      whatsappUtility: 410,
      whatsappMarketing: 218,
      whatsappEstimatedCharges: '₹ 1,420.50 (Sample)',
      callEventsDetected: 1250,
      callActiveRules: 2,
    );
  }

  @override
  Future<List<BillingInvoice>> fetchInvoices() async {
    return const [
      BillingInvoice(
        invoiceNumber: 'ADS-2026-001',
        dateLabel: '01 Dec 2026',
        planName: 'Standard Plan (Monthly)',
        subtotalLabel: '₹499.00',
        taxLabel: '₹89.82',
        amountLabel: '₹588.82',
        status: InvoiceStatus.paid,
        paymentMethodLabel: 'UPI',
      ),
      BillingInvoice(
        invoiceNumber: 'ADS-2026-002',
        dateLabel: '01 Nov 2026',
        planName: 'Starter Plan (Monthly)',
        subtotalLabel: '₹299.00',
        taxLabel: '₹53.82',
        amountLabel: '₹352.82',
        status: InvoiceStatus.paid,
        paymentMethodLabel: 'Card',
      ),
      BillingInvoice(
        invoiceNumber: 'ADS-2026-003',
        dateLabel: '15 Oct 2026',
        planName: 'Standard Plan Upgrade',
        subtotalLabel: '₹499.00',
        taxLabel: '₹89.82',
        amountLabel: '₹588.82',
        status: InvoiceStatus.failed,
        paymentMethodLabel: 'Net Banking',
      ),
    ];
  }
}

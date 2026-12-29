import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../../core/services/supabase_service.dart';
import '../domain/subscription_models.dart';
import 'subscription_repository.dart';

/// Supabase-backed repository for `subscription_plans`, `user_subscriptions`,
/// `usage_records`, and `payments`. Never activates paid plans client-side.
class SupabaseSubscriptionRepository implements SubscriptionRepository {
  SupabaseSubscriptionRepository({this.client});

  final sb.SupabaseClient? client;

  sb.SupabaseClient get _supabase => client ?? SupabaseService.client;

  String? get _userId => _supabase.auth.currentUser?.id;

  @override
  Future<List<SubscriptionPlan>> fetchPlans() async {
    try {
      final rows = await _supabase
          .from('subscription_plans')
          .select('plan_name, monthly_price, sms_limit, feature_limits')
          .eq('is_active', true)
          .order('monthly_price', ascending: true);

      if (rows.isEmpty) {
        return SampleSubscriptionRepository.samplePlans;
      }

      return rows.map((row) {
        final rawName = (row['plan_name'] as String? ?? 'STARTER').trim();
        final tier = switch (rawName.toUpperCase()) {
          'BUSINESS' => SubscriptionPlanTier.business,
          'STANDARD' => SubscriptionPlanTier.standard,
          _ => SubscriptionPlanTier.starter,
        };
        final smsLimit = row['sms_limit'] as int? ?? 100;
        final priceNum = (row['monthly_price'] as num?)?.round() ?? 299;
        final displayName =
            rawName[0].toUpperCase() + rawName.substring(1).toLowerCase();

        return SubscriptionPlan(
          tier: tier,
          name: displayName,
          monthlyPriceInr: priceNum,
          smsQuota: smsLimit,
          isPopular: tier == SubscriptionPlanTier.standard,
          features: [
            '$smsLimit SMS credits / month (provisional)',
            if (tier == SubscriptionPlanTier.starter)
              'Basic automation features'
            else if (tier == SubscriptionPlanTier.standard)
              'Multiple automation rules & usage dashboard'
            else
              'Unlimited rules & detailed activity history',
          ],
        );
      }).toList();
    } catch (_) {
      return SampleSubscriptionRepository.samplePlans;
    }
  }

  @override
  Future<ActiveSubscription> fetchActiveSubscription() async {
    final userId = _userId;
    if (userId == null) {
      return ActiveSubscription(
        plan: SampleSubscriptionRepository.samplePlans.first,
        statusLabel: 'Not Subscribed',
        startDateLabel: '—',
        renewalDateLabel: '—',
        billingCycleLabel: 'No active plan',
      );
    }

    try {
      final row = await _supabase
          .from('user_subscriptions')
          .select(
            'subscription_status, start_date, renewal_date, subscription_plans(plan_name, monthly_price, sms_limit)',
          )
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(1)
          .maybeSingle();

      if (row == null) {
        return ActiveSubscription(
          plan: SampleSubscriptionRepository.samplePlans.first,
          statusLabel: 'Free / Unsubscribed',
          startDateLabel: '—',
          renewalDateLabel: '—',
          billingCycleLabel: 'Select a plan to subscribe',
        );
      }

      final planMap = row['subscription_plans'] as Map<String, dynamic>?;
      final planName = (planMap?['plan_name'] as String?) ?? 'STARTER';
      final tier = switch (planName.toUpperCase()) {
        'BUSINESS' => SubscriptionPlanTier.business,
        'STANDARD' => SubscriptionPlanTier.standard,
        _ => SubscriptionPlanTier.starter,
      };
      final plan = SubscriptionPlan(
        tier: tier,
        name: planName[0].toUpperCase() + planName.substring(1).toLowerCase(),
        monthlyPriceInr: (planMap?['monthly_price'] as num?)?.round() ?? 299,
        smsQuota: planMap?['sms_limit'] as int? ?? 100,
        isPopular: tier == SubscriptionPlanTier.standard,
        features: const [],
      );

      final rawStatus = row['subscription_status'] as String? ?? 'pending_payment';
      final statusLabel = switch (rawStatus) {
        'active' => 'Active',
        'cancelled' => 'Cancelled',
        'expired' => 'Expired',
        'past_due' => 'Past Due',
        _ => 'Pending Payment',
      };

      return ActiveSubscription(
        plan: plan,
        statusLabel: statusLabel,
        startDateLabel: _formatDate(row['start_date'] as String?),
        renewalDateLabel: _formatDate(row['renewal_date'] as String?),
        billingCycleLabel: 'Monthly',
      );
    } catch (_) {
      return ActiveSubscription(
        plan: SampleSubscriptionRepository.samplePlans.first,
        statusLabel: 'Unavailable',
        startDateLabel: '—',
        renewalDateLabel: '—',
        billingCycleLabel: 'Monthly',
      );
    }
  }

  @override
  Future<ChannelUsageBreakdown> fetchUsageBreakdown() async {
    final userId = _userId;
    if (userId == null) {
      return const ChannelUsageBreakdown(
        smsQuota: 0,
        smsUsed: 0,
        whatsappSent: 0,
        whatsappService: 0,
        whatsappUtility: 0,
        whatsappMarketing: 0,
        whatsappEstimatedCharges: '₹ 0.00',
        callEventsDetected: 0,
        callActiveRules: 0,
      );
    }

    try {
      final sub = await fetchActiveSubscription();
      final rows = await _supabase
          .from('usage_records')
          .select('channel, usage_type, quantity')
          .eq('user_id', userId);

      var smsUsed = 0;
      var waSent = 0;
      var waService = 0;
      var waUtility = 0;
      var waMarketing = 0;
      var callDetected = 0;

      for (final row in rows) {
        final channel = row['channel'] as String? ?? '';
        final type = row['usage_type'] as String? ?? '';
        final qty = row['quantity'] as int? ?? 0;

        if (channel == 'SMS' && type == 'sms_sent') {
          smsUsed += qty;
        } else if (channel == 'WhatsApp') {
          waSent += qty;
          if (type == 'wa_utility') {
            waUtility += qty;
          } else if (type == 'wa_marketing') {
            waMarketing += qty;
          } else {
            waService += qty;
          }
        } else if (channel == 'Call' && type == 'call_detected') {
          callDetected += qty;
        }
      }

      return ChannelUsageBreakdown(
        smsQuota: sub.plan.smsQuota,
        smsUsed: smsUsed,
        whatsappSent: waSent,
        whatsappService: waService,
        whatsappUtility: waUtility,
        whatsappMarketing: waMarketing,
        whatsappEstimatedCharges: 'Provider-billed',
        callEventsDetected: callDetected,
        callActiveRules: 0,
      );
    } catch (_) {
      return const ChannelUsageBreakdown(
        smsQuota: 0,
        smsUsed: 0,
        whatsappSent: 0,
        whatsappService: 0,
        whatsappUtility: 0,
        whatsappMarketing: 0,
        whatsappEstimatedCharges: '₹ 0.00',
        callEventsDetected: 0,
        callActiveRules: 0,
      );
    }
  }

  @override
  Future<List<BillingInvoice>> fetchInvoices() async {
    final userId = _userId;
    if (userId == null) return const [];

    try {
      final rows = await _supabase
          .from('payments')
          .select('amount, currency, payment_status, payment_reference, created_at')
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return rows.map((row) {
        final total = (row['amount'] as num?)?.toDouble() ?? 0.0;
        final subtotal = total / 1.18;
        final gst = total - subtotal;
        final status = switch (row['payment_status'] as String? ?? '') {
          'paid' => InvoiceStatus.paid,
          'failed' => InvoiceStatus.failed,
          _ => InvoiceStatus.pending,
        };

        return BillingInvoice(
          invoiceNumber: (row['payment_reference'] as String?) ?? 'ADS-INV',
          dateLabel: _formatDate(row['created_at'] as String?),
          planName: 'Adsscope Subscription',
          subtotalLabel: '₹${subtotal.toStringAsFixed(2)}',
          taxLabel: '₹${gst.toStringAsFixed(2)}',
          amountLabel: '₹${total.toStringAsFixed(2)}',
          status: status,
          paymentMethodLabel: 'Razorpay',
        );
      }).toList();
    } catch (_) {
      return const [];
    }
  }

  String _formatDate(String? raw) {
    final dt = DateTime.tryParse(raw ?? '')?.toLocal();
    if (dt == null) return '—';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
  }
}

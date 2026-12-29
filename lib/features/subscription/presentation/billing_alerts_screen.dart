import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';

enum _AlertCategory { all, sms, billing, whatsapp }

class _AlertItem {
  const _AlertItem({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.variant,
    required this.badge,
    required this.timestamp,
    this.actionLabel,
    this.actionRoute,
  });

  final String id;
  final String title;
  final String description;
  final _AlertCategory category;
  final StatusBadgeVariant variant;
  final String badge;
  final String timestamp;
  final String? actionLabel;
  final String? actionRoute;
}

/// Billing & usage alerts screen faithful to Stitch 8.7.
class BillingAlertsScreen extends StatefulWidget {
  const BillingAlertsScreen({super.key});

  @override
  State<BillingAlertsScreen> createState() => _BillingAlertsScreenState();
}

class _BillingAlertsScreenState extends State<BillingAlertsScreen> {
  _AlertCategory _selected = _AlertCategory.all;
  final Set<String> _readIds = {};

  static const _alerts = [
    _AlertItem(
      id: 'a1',
      title: '75% SMS usage reached',
      description:
          'Triggered when your monthly subscription SMS usage crosses 75%.',
      category: _AlertCategory.sms,
      variant: StatusBadgeVariant.warning,
      badge: 'Warning',
      timestamp: 'Today · 10:14 AM',
      actionLabel: 'View SMS Usage',
      actionRoute: AppRoutes.smsUsageDashboard,
    ),
    _AlertItem(
      id: 'a2',
      title: '90% SMS usage reached',
      description:
          'Triggered when your monthly subscription SMS usage crosses 90%.',
      category: _AlertCategory.sms,
      variant: StatusBadgeVariant.warning,
      badge: 'Critical',
      timestamp: 'Yesterday · 6:40 PM',
      actionLabel: 'Upgrade Plan',
      actionRoute: AppRoutes.planComparison,
    ),
    _AlertItem(
      id: 'a3',
      title: 'SMS quota exhausted',
      description:
          'Automated SMS replies pause until renewal or plan upgrade.',
      category: _AlertCategory.sms,
      variant: StatusBadgeVariant.error,
      badge: 'Blocked',
      timestamp: '12 Dec · 4:15 PM',
      actionLabel: 'Upgrade Plan',
      actionRoute: AppRoutes.planComparison,
    ),
    _AlertItem(
      id: 'a4',
      title: 'WhatsApp usage alert',
      description:
          'Tracks Meta conversation charges and template delivery alerts.',
      category: _AlertCategory.whatsapp,
      variant: StatusBadgeVariant.secondary,
      badge: 'Meta API',
      timestamp: '10 Dec · 2:20 PM',
      actionLabel: 'WhatsApp Usage',
      actionRoute: AppRoutes.whatsappUsage,
    ),
    _AlertItem(
      id: 'a5',
      title: 'Subscription renewal reminder',
      description: 'Sent 3 days before your monthly billing cycle renews.',
      category: _AlertCategory.billing,
      variant: StatusBadgeVariant.primary,
      badge: 'Reminder',
      timestamp: '08 Dec · 9:00 AM',
      actionLabel: 'Billing History',
      actionRoute: AppRoutes.paymentHistory,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final filtered = _selected == _AlertCategory.all
        ? _alerts
        : _alerts.where((a) => a.category == _selected).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Billing & Usage Alerts'),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _readIds.addAll(_alerts.map((a) => a.id));
              });
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.secondary),
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            ResponsiveBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final (cat, label) in [
                          (_AlertCategory.all, 'All (${_alerts.length})'),
                          (_AlertCategory.sms, 'SMS Usage'),
                          (_AlertCategory.billing, 'Billing'),
                          (_AlertCategory.whatsapp, 'WhatsApp'),
                        ]) ...[
                          ChoiceChip(
                            label: Text(label),
                            selected: _selected == cat,
                            onSelected: (_) => setState(() => _selected = cat),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  for (final alert in filtered) ...[
                    AppCard(
                      borderColor: alert.variant == StatusBadgeVariant.error
                          ? AppColors.error.withValues(alpha: 0.4)
                          : AppColors.borderSubtle,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (!_readIds.contains(alert.id)) ...[
                                Container(
                                  width: 8,
                                  height: 8,
                                  margin: const EdgeInsets.only(
                                    top: 6,
                                    right: AppSpacing.sm,
                                  ),
                                  decoration: const BoxDecoration(
                                    color: AppColors.secondary,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      alert.title,
                                      style: textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      alert.description,
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              StatusBadge(
                                label: alert.badge,
                                variant: alert.variant,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  alert.timestamp,
                                  style: textTheme.labelSmall,
                                ),
                              ),
                              if (alert.actionLabel != null &&
                                  alert.actionRoute != null)
                                TextButton(
                                  onPressed: () {
                                    setState(() => _readIds.add(alert.id));
                                    Navigator.of(context)
                                        .pushNamed(alert.actionRoute!);
                                  },
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.secondary,
                                  ),
                                  child: Text(alert.actionLabel!),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

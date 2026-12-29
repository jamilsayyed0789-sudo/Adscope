import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import 'subscription_controller.dart';

/// Detailed SMS usage & quota dashboard faithful to Stitch 8.5.
class SmsUsageDashboardScreen extends StatefulWidget {
  const SmsUsageDashboardScreen({
    super.key,
    required this.controller,
  });

  final SubscriptionController controller;

  @override
  State<SmsUsageDashboardScreen> createState() =>
      _SmsUsageDashboardScreenState();
}

class _SmsUsageDashboardScreenState extends State<SmsUsageDashboardScreen> {
  int _simulatedPercent = 64;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final usage = widget.controller.usage;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('SMS Usage Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Billing & Usage Alerts',
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.billingAlerts),
            icon: const Icon(Icons.notifications_active_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: usage == null
            ? const AppLoadingIndicator()
            : SingleChildScrollView(
                child: ResponsiveBody(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppCard(
                        borderColor: AppColors.borderSubtle,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Your Subscription SMS Quota',
                              style: textTheme.bodySmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${usage.smsUsed} / ${usage.smsQuota} SMS',
                              style: textTheme.headlineMedium,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusFull),
                              child: LinearProgressIndicator(
                                value: usage.smsProgress,
                                minHeight: 10,
                                backgroundColor: AppColors.surfaceElevated,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              '${usage.smsRemaining} messages remaining this billing cycle.',
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppCard(
                        backgroundColor: AppColors.surfaceSubtle,
                        borderColor: AppColors.borderSubtle,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              color: AppColors.secondary,
                              size: 20,
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Text(
                                'Platform Demo Budget (10,000 / mo): Global platform-level SMS capacity is managed separately from your individual subscription quota (${usage.smsQuota} / mo).',
                                style: textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppCard(
                        borderColor: AppColors.borderSubtle,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Usage Threshold Simulator',
                              style: textTheme.titleMedium,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.sm,
                              children: [64, 75, 90, 100].map((pct) {
                                final selected = _simulatedPercent == pct;
                                return ChoiceChip(
                                  label: Text('$pct%'),
                                  selected: selected,
                                  onSelected: (_) =>
                                      setState(() => _simulatedPercent = pct),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            _ThresholdRow(
                              label: '75% Warning Alert',
                              status: _simulatedPercent >= 75
                                  ? 'Triggered'
                                  : 'Not Reached',
                              variant: _simulatedPercent >= 75
                                  ? StatusBadgeVariant.warning
                                  : StatusBadgeVariant.success,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            _ThresholdRow(
                              label: '90% Critical Alert',
                              status: _simulatedPercent >= 90
                                  ? 'Triggered'
                                  : 'Not Reached',
                              variant: _simulatedPercent >= 90
                                  ? StatusBadgeVariant.warning
                                  : StatusBadgeVariant.success,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            _ThresholdRow(
                              label: '100% Quota Exhausted',
                              status: _simulatedPercent >= 100
                                  ? 'Blocked'
                                  : 'Not Reached',
                              variant: _simulatedPercent >= 100
                                  ? StatusBadgeVariant.error
                                  : StatusBadgeVariant.secondary,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppPrimaryButton(
                        label: 'Upgrade SMS Plan',
                        onPressed: () => Navigator.of(context)
                            .pushNamed(AppRoutes.planComparison),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

class _ThresholdRow extends StatelessWidget {
  const _ThresholdRow({
    required this.label,
    required this.status,
    required this.variant,
  });

  final String label;
  final String status;
  final StatusBadgeVariant variant;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
        const SizedBox(width: AppSpacing.sm),
        StatusBadge(label: status, variant: variant),
      ],
    );
  }
}

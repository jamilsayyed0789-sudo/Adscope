import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import 'subscription_controller.dart';

/// Pricing plans comparison screen faithful to Stitch 8.2_plan_comparison.
class PlanComparisonScreen extends StatefulWidget {
  const PlanComparisonScreen({
    super.key,
    required this.controller,
  });

  final SubscriptionController controller;

  @override
  State<PlanComparisonScreen> createState() => _PlanComparisonScreenState();
}

class _PlanComparisonScreenState extends State<PlanComparisonScreen> {
  bool _isAnnual = false;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final currentTier = widget.controller.activeSubscription?.plan.tier;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Pricing Plans')),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            ResponsiveBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Provisional sample pricing shown for UI preview. Final commercial pricing will be configured on the backend.',
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    padding: const EdgeInsets.all(6),
                    borderColor: AppColors.borderSubtle,
                    child: Row(
                      children: [
                        Expanded(
                          child: _BillingCycleTab(
                            label: 'Monthly',
                            selected: !_isAnnual,
                            onTap: () => setState(() => _isAnnual = false),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _BillingCycleTab(
                            label: 'Annual (Save 17%)',
                            selected: _isAnnual,
                            onTap: () => setState(() => _isAnnual = true),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  for (final plan in widget.controller.plans) ...[
                    Builder(
                      builder: (context) {
                        final displayPrice = _isAnnual
                            ? (plan.monthlyPriceInr * 10)
                            : plan.monthlyPriceInr;
                        final periodLabel = _isAnnual ? 'year' : 'month';
                        return AppCard(
                          backgroundColor: plan.isPopular
                              ? AppColors.primaryContainer.withValues(alpha: 0.45)
                              : AppColors.surface,
                          borderColor: plan.isPopular
                              ? AppColors.primary
                              : AppColors.borderSubtle,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${plan.name.toUpperCase()} PLAN',
                                      style: textTheme.labelMedium?.copyWith(
                                        color: AppColors.secondary,
                                      ),
                                    ),
                                  ),
                                  if (plan.tier == currentTier)
                                    const StatusBadge(
                                      label: 'Current Plan',
                                      variant: StatusBadgeVariant.success,
                                    )
                                  else if (plan.isPopular)
                                    const StatusBadge(
                                      label: 'Recommended',
                                      variant: StatusBadgeVariant.primary,
                                    ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                '₹$displayPrice / $periodLabel',
                                style: textTheme.headlineMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${plan.smsQuota} SMS allowance / month',
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.secondary,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              const Divider(),
                              const SizedBox(height: AppSpacing.md),
                              for (final feature in plan.features) ...[
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.check_circle_outline_rounded,
                                        color: AppColors.secondary,
                                        size: 16,
                                      ),
                                      const SizedBox(width: AppSpacing.sm),
                                      Expanded(
                                        child: Text(
                                          feature,
                                          style: textTheme.bodySmall,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              const SizedBox(height: AppSpacing.md),
                              AppPrimaryButton(
                                label: 'Select ${plan.name} Plan',
                                onPressed: () {
                                  widget.controller.selectPlanForCheckout(plan);
                                  Navigator.of(context)
                                      .pushNamed(AppRoutes.paymentCheckout);
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  AppCard(
                    onTap: () => Navigator.of(context)
                        .pushNamed(AppRoutes.upgradeConfirmation),
                    borderColor: AppColors.borderSubtle,
                    child: Row(
                      children: [
                        const Icon(
                          Icons.swap_horiz_rounded,
                          color: AppColors.secondary,
                          size: 20,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            'Manage Subscription & Plan Changes',
                            style: textTheme.titleSmall,
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BillingCycleTab extends StatelessWidget {
  const _BillingCycleTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          textAlign: TextAlign.center,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: selected
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
              ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import 'subscription_controller.dart';

/// Subscription & Usage tab faithful to Stitch 8.1_usage_plan.
class UsagePlanScreen extends StatefulWidget {
  const UsagePlanScreen({
    super.key,
    required this.controller,
  });

  final SubscriptionController controller;

  @override
  State<UsagePlanScreen> createState() => _UsagePlanScreenState();
}

class _UsagePlanScreenState extends State<UsagePlanScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.controller.isLoading &&
        widget.controller.activeSubscription == null) {
      widget.controller.load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        if (widget.controller.isLoading ||
            widget.controller.activeSubscription == null ||
            widget.controller.usage == null) {
          return const AppLoadingIndicator(
            message: 'Loading subscription & usage...',
          );
        }

        final sub = widget.controller.activeSubscription!;
        final usage = widget.controller.usage!;

        return ListView(
          padding: EdgeInsets.zero,
          children: [
            ResponsiveBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Current Plan Card
                  AppCard(
                    backgroundColor: AppColors.primaryContainer,
                    borderColor: AppColors.primary.withValues(alpha: 0.45),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${sub.plan.name.toUpperCase()} PLAN',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: AppColors.onPrimaryContainer
                                        .withValues(alpha: 0.8),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '₹${sub.plan.monthlyPriceInr} / month',
                                  style: textTheme.headlineMedium?.copyWith(
                                    color: AppColors.onPrimaryContainer,
                                  ),
                                ),
                              ],
                            ),
                            StatusBadge(
                              label: sub.statusLabel,
                              variant: StatusBadgeVariant.success,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Divider(
                          color: AppColors.primary.withValues(alpha: 0.3),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Expanded(
                              child: _PlanMeta(
                                label: 'Start Date',
                                value: sub.startDateLabel,
                              ),
                            ),
                            Expanded(
                              child: _PlanMeta(
                                label: 'Next Renewal',
                                value: sub.renewalDateLabel,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        _PlanMeta(
                          label: 'Billing Cycle & Quota',
                          value:
                              '${sub.billingCycleLabel} · ${sub.plan.smsQuota} SMS/mo',
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Row(
                          children: [
                            Expanded(
                              child: AppPrimaryButton(
                                label: 'Upgrade Plan',
                                onPressed: () => Navigator.of(context)
                                    .pushNamed(AppRoutes.planComparison),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm + 2),
                            Expanded(
                              child: AppSecondaryButton(
                                label: 'Manage Plan',
                                onPressed: () => Navigator.of(context)
                                    .pushNamed(AppRoutes.upgradeConfirmation),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // SMS Usage Card
                  AppCard(
                    borderColor: AppColors.borderSubtle,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'SMS Quota (${sub.plan.name})',
                              style: textTheme.titleMedium,
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(context)
                                  .pushNamed(AppRoutes.smsUsageDashboard),
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.secondary,
                                padding: EdgeInsets.zero,
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text('Details'),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${usage.smsUsed} of ${usage.smsQuota} used',
                              style: textTheme.bodySmall,
                            ),
                            Text(
                              '${usage.smsRemaining} left',
                              style: textTheme.labelMedium?.copyWith(
                                color: AppColors.secondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusFull),
                          child: LinearProgressIndicator(
                            value: usage.smsProgress,
                            minHeight: 8,
                            backgroundColor: AppColors.surfaceElevated,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // WhatsApp & Call Usage Summary Cards
                  Row(
                    children: [
                      Expanded(
                        child: AppCard(
                          onTap: () => Navigator.of(context)
                              .pushNamed(AppRoutes.whatsappUsage),
                          borderColor: AppColors.borderSubtle,
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'WhatsApp Usage',
                                style: textTheme.labelLarge,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${usage.whatsappSent} sent',
                                style: textTheme.titleMedium?.copyWith(
                                  color: AppColors.secondary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Est. ${usage.whatsappEstimatedCharges}',
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: AppCard(
                          onTap: () => Navigator.of(context)
                              .pushNamed(AppRoutes.callDashboard),
                          borderColor: AppColors.borderSubtle,
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Call Automation',
                                style: textTheme.labelLarge,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${usage.callEventsDetected} events',
                                style: textTheme.titleMedium?.copyWith(
                                  color: AppColors.warning,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${usage.callActiveRules} active rules',
                                style: textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Module Links
                  AppCard(
                    padding: EdgeInsets.zero,
                    borderColor: AppColors.borderSubtle,
                    child: Column(
                      children: [
                        _NavLinkTile(
                          icon: Icons.sms_outlined,
                          title: 'SMS Usage Dashboard',
                          subtitle: 'Quota, breakdown & alerts',
                          onTap: () => Navigator.of(context)
                              .pushNamed(AppRoutes.smsUsageDashboard),
                        ),
                        const Divider(),
                        _NavLinkTile(
                          icon: Icons.chat_outlined,
                          title: 'WhatsApp Usage Dashboard',
                          subtitle: 'Categories & est. Meta charges',
                          onTap: () => Navigator.of(context)
                              .pushNamed(AppRoutes.whatsappUsage),
                        ),
                        const Divider(),
                        _NavLinkTile(
                          icon: Icons.workspace_premium_outlined,
                          title: 'Pricing Plans',
                          subtitle: 'Starter, Standard & Business',
                          onTap: () => Navigator.of(context)
                              .pushNamed(AppRoutes.planComparison),
                        ),
                        const Divider(),
                        _NavLinkTile(
                          icon: Icons.receipt_long_outlined,
                          title: 'Billing History',
                          subtitle: 'Invoices & previews',
                          onTap: () => Navigator.of(context)
                              .pushNamed(AppRoutes.paymentHistory),
                        ),
                        const Divider(),
                        _NavLinkTile(
                          icon: Icons.notifications_active_outlined,
                          iconColor: AppColors.warning,
                          title: 'Usage & Billing Alerts',
                          subtitle: '75%, 90% & renewal notices',
                          onTap: () => Navigator.of(context)
                              .pushNamed(AppRoutes.billingAlerts),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PlanMeta extends StatelessWidget {
  const _PlanMeta({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(
            color: AppColors.onPrimaryContainer.withValues(alpha: 0.75),
          ),
        ),
        Text(
          value,
          style: textTheme.labelLarge?.copyWith(
            color: AppColors.onPrimaryContainer,
          ),
        ),
      ],
    );
  }
}

class _NavLinkTile extends StatelessWidget {
  const _NavLinkTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.iconColor = AppColors.secondary,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: iconColor),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.textSecondary,
      ),
    );
  }
}

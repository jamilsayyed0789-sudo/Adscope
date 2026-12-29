import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import 'subscription_controller.dart';

/// Manage subscription & renewal screen faithful to Stitch 8.4.
class UpgradeConfirmationScreen extends StatefulWidget {
  const UpgradeConfirmationScreen({
    super.key,
    required this.controller,
  });

  final SubscriptionController controller;

  @override
  State<UpgradeConfirmationScreen> createState() =>
      _UpgradeConfirmationScreenState();
}

class _UpgradeConfirmationScreenState extends State<UpgradeConfirmationScreen> {
  bool _autoRenew = true;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final sub = widget.controller.activeSubscription;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Manage Subscription')),
      body: SafeArea(
        child: sub == null
            ? const AppLoadingIndicator()
            : SingleChildScrollView(
                child: ResponsiveBody(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${sub.plan.name} Plan',
                                  style: textTheme.headlineSmall,
                                ),
                                StatusBadge(
                                  label: sub.statusLabel,
                                  variant: StatusBadgeVariant.success,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              '₹${sub.plan.monthlyPriceInr}/month · ${sub.plan.smsQuota} SMS allowance',
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Monthly Auto-Renew (Preview)'),
                              value: _autoRenew,
                              onChanged: (v) => setState(() => _autoRenew = v),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      AppPrimaryButton(
                        label: 'Change Plan',
                        onPressed: () => Navigator.of(context)
                            .pushNamed(AppRoutes.planComparison),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppSecondaryButton(
                        label: 'View Billing History',
                        onPressed: () => Navigator.of(context)
                            .pushNamed(AppRoutes.paymentHistory),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../theme/app_colors.dart';
import '../../../../theme/app_spacing.dart';
import '../../../../widgets/widgets.dart';
import '../../domain/dashboard_models.dart';

/// Upgrade plan banner card matching Stitch 2.1_main_dashboard.
class SubscriptionSummaryCard extends StatelessWidget {
  const SubscriptionSummaryCard({
    super.key,
    required this.usage,
    required this.onUpgradeTap,
  });

  final MonthlyUsageSummary usage;
  final VoidCallback onUpgradeTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      onTap: onUpgradeTap,
      backgroundColor: AppColors.primaryContainer,
      borderColor: AppColors.primary.withValues(alpha: 0.4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Upgrade to Business Plan',
                  style: textTheme.labelLarge?.copyWith(
                    color: AppColors.onPrimaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Current: ${usage.planName} (${usage.smsQuota} SMS/mo) · Renews ${usage.renewalDateLabel}',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.onPrimaryContainer.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          const Icon(
            Icons.arrow_forward_rounded,
            color: AppColors.onPrimaryContainer,
            size: 22,
          ),
        ],
      ),
    );
  }
}

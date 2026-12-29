import 'package:flutter/material.dart';

import '../../../../theme/app_colors.dart';
import '../../../../theme/app_spacing.dart';
import '../../../../widgets/widgets.dart';
import '../../domain/dashboard_models.dart';

/// Monthly usage progress bars and 6-month mini bar chart (Stitch 2.1).
class MonthlyUsageCard extends StatelessWidget {
  const MonthlyUsageCard({
    super.key,
    required this.usage,
    required this.onDetailsTap,
  });

  final MonthlyUsageSummary usage;
  final VoidCallback onDetailsTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      borderColor: AppColors.borderSubtle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Monthly Usage', style: textTheme.titleMedium),
              TextButton(
                onPressed: onDetailsTap,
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
          const SizedBox(height: AppSpacing.md),
          _QuotaBar(
            label: 'SMS Quota',
            countLabel: '${usage.smsUsed} / ${usage.smsQuota}',
            progress: usage.smsUsageProgress,
            barColor: AppColors.primary,
          ),
          const SizedBox(height: AppSpacing.md),
          _QuotaBar(
            label: 'WhatsApp Messages',
            countLabel: '${usage.whatsappUsed} / ${usage.whatsappQuota}',
            progress: usage.whatsappUsageProgress,
            barColor: AppColors.secondary,
          ),
          const SizedBox(height: AppSpacing.lg),
          const Divider(),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Replies sent (last 6 months)',
            style: textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 80,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: usage.monthlyBars.map((bar) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: FractionallySizedBox(
                              heightFactor: bar.fraction.clamp(0.15, 1.0),
                              child: Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: bar.isCurrentMonth
                                      ? AppColors.secondary
                                      : AppColors.primary.withValues(alpha: 0.6),
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(AppSpacing.radiusSm),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          bar.monthLabel,
                          style: textTheme.labelSmall?.copyWith(
                            color: bar.isCurrentMonth
                                ? AppColors.textPrimary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuotaBar extends StatelessWidget {
  const _QuotaBar({
    required this.label,
    required this.countLabel,
    required this.progress,
    required this.barColor,
  });

  final String label;
  final String countLabel;
  final double progress;
  final Color barColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: textTheme.bodySmall?.copyWith(color: AppColors.textPrimary)),
            Text(countLabel, style: textTheme.bodySmall),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: AppColors.surfaceElevated,
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
          ),
        ),
      ],
    );
  }
}

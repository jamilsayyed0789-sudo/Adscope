import 'package:flutter/material.dart';

import '../../../../theme/app_colors.dart';
import '../../../../theme/app_spacing.dart';
import '../../../../widgets/widgets.dart';
import '../../domain/dashboard_models.dart';

/// Compact 2-column statistics grid matching Stitch 2.1_main_dashboard.
class OverviewStatsGrid extends StatelessWidget {
  const OverviewStatsGrid({
    super.key,
    required this.stats,
  });

  final DashboardOverviewStats stats;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return TwoColumnGrid(
      children: [
        _StatTile(
          label: 'Active Automations',
          value: '${stats.activeAutomations}',
          valueColor: AppColors.secondary,
          trailing: const StatusBadge(
            label: 'Live',
            variant: StatusBadgeVariant.success,
          ),
        ),
        _StatTile(
          label: 'Messages Sent',
          value: '${stats.messagesSent}',
          valueColor: AppColors.textPrimary,
        ),
        _StatTile(
          label: 'Successful Replies',
          value: '${stats.successfulReplies}',
          valueColor: AppColors.success,
        ),
        _StatTile(
          label: 'Failed Automations',
          value: '${stats.failedAutomations}',
          valueColor: AppColors.error,
        ),
        _StatTile(
          label: 'Remaining SMS Quota',
          value: '${stats.remainingSmsQuota}',
          valueColor: AppColors.textPrimary,
        ),
        _StatTile(
          label: 'Success Rate',
          value: '${stats.successRatePercent.toStringAsFixed(1)}%',
          valueColor: AppColors.success,
          valueStyle: textTheme.headlineSmall?.copyWith(
            color: AppColors.success,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.valueColor,
    this.trailing,
    this.valueStyle,
  });

  final String label;
  final String value;
  final Color valueColor;
  final Widget? trailing;
  final TextStyle? valueStyle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      padding: const EdgeInsets.all(14),
      borderColor: AppColors.borderSubtle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: textTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Row(
            children: [
              Flexible(
                child: Text(
                  value,
                  style: valueStyle ??
                      textTheme.headlineMedium?.copyWith(color: valueColor),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: AppSpacing.sm),
                trailing!,
              ],
            ],
          ),
        ],
      ),
    );
  }
}

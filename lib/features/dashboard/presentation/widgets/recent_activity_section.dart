import 'package:flutter/material.dart';

import '../../../../theme/app_colors.dart';
import '../../../../theme/app_spacing.dart';
import '../../../../widgets/widgets.dart';
import '../../domain/dashboard_models.dart';

/// Recent activity list matching Stitch 2.1_main_dashboard.
class RecentActivitySection extends StatelessWidget {
  const RecentActivitySection({
    super.key,
    required this.activities,
    required this.onViewAll,
  });

  final List<RecentActivityItem> activities;
  final VoidCallback onViewAll;

  (IconData icon, Color bg, Color fg) _visuals(AutomationChannelType type) {
    return switch (type) {
      AutomationChannelType.sms => (
          Icons.sms_outlined,
          AppColors.primaryContainer,
          AppColors.onPrimaryContainer,
        ),
      AutomationChannelType.whatsapp => (
          Icons.chat_outlined,
          AppColors.secondaryContainer,
          AppColors.onSecondaryContainer,
        ),
      AutomationChannelType.call => (
          Icons.phone_missed_outlined,
          AppColors.warningContainer,
          AppColors.onWarningContainer,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeading(
          title: 'Recent Activity',
          actionLabel: 'View All',
          onAction: onViewAll,
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          padding: EdgeInsets.zero,
          borderColor: AppColors.borderSubtle,
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: activities.length,
            separatorBuilder: (_, _) => const Divider(),
            itemBuilder: (_, index) {
              final item = activities[index];
              final (icon, bg, fg) = _visuals(item.channel);
              return Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      ),
                      child: Icon(icon, color: fg, size: 18),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.eventType,
                            style: textTheme.labelMedium?.copyWith(
                              color: AppColors.textPrimary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${item.automationAction} · ${item.maskedCustomerNumber}',
                            style: textTheme.bodySmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    StatusBadge(
                      label: item.statusLabel,
                      variant: item.isSuccess
                          ? StatusBadgeVariant.success
                          : StatusBadgeVariant.error,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

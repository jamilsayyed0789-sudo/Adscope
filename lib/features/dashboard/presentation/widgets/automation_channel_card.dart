import 'package:flutter/material.dart';

import '../../../../theme/app_colors.dart';
import '../../../../theme/app_spacing.dart';
import '../../../../widgets/widgets.dart';
import '../../domain/dashboard_models.dart';

/// Channel card faithful to Stitch 2.1_main_dashboard (icon, status, switch,
/// description, and compact action button).
class AutomationChannelCard extends StatelessWidget {
  const AutomationChannelCard({
    super.key,
    required this.summary,
    required this.onToggle,
    required this.onManageTap,
  });

  final ChannelSummary summary;
  final ValueChanged<bool> onToggle;
  final VoidCallback onManageTap;

  (IconData icon, Color bg, Color fg) _channelVisuals(
    AutomationChannelType type,
  ) {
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
    final (icon, iconBg, iconFg) = _channelVisuals(summary.channel);

    return AppCard(
      borderColor: AppColors.borderSubtle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Icon(icon, color: iconFg, size: 22),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(summary.title, style: textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        StatusBadge(
                          label: summary.statusLabel,
                          variant: summary.isActive
                              ? StatusBadgeVariant.success
                              : StatusBadgeVariant.neutral,
                        ),
                        Text(
                          '${summary.activeRulesCount} active rules',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Switch(
                value: summary.isActive,
                onChanged: onToggle,
                activeThumbColor: AppColors.textPrimary,
                activeTrackColor: AppColors.primary,
                inactiveThumbColor: AppColors.textSecondary,
                inactiveTrackColor: AppColors.surfaceElevated,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Text(
                  summary.description,
                  style: textTheme.bodySmall,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              OutlinedButton(
                onPressed: onManageTap,
                style: OutlinedButton.styleFrom(
                  backgroundColor: AppColors.surfaceElevated,
                  foregroundColor: AppColors.textPrimary,
                  side: const BorderSide(color: AppColors.border),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  minimumSize: Size.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  ),
                  textStyle: textTheme.labelMedium,
                ),
                child: Text(summary.actionLabel),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

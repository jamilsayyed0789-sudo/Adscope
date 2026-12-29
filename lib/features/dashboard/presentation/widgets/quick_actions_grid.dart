import 'package:flutter/material.dart';

import '../../../../theme/app_colors.dart';
import '../../../../theme/app_spacing.dart';
import '../../../../widgets/widgets.dart';

/// Quick-action buttons for creating automations or opening activity logs.
class QuickActionsGrid extends StatelessWidget {
  const QuickActionsGrid({
    super.key,
    required this.onCreateSms,
    required this.onCreateWhatsApp,
    required this.onCreateCall,
    required this.onViewActivity,
  });

  final VoidCallback onCreateSms;
  final VoidCallback onCreateWhatsApp;
  final VoidCallback onCreateCall;
  final VoidCallback onViewActivity;

  @override
  Widget build(BuildContext context) {
    final actions = [
      (
        'Create SMS Automation',
        Icons.sms_outlined,
        AppColors.primary,
        onCreateSms,
      ),
      (
        'Create WhatsApp Automation',
        Icons.chat_bubble_outline_rounded,
        AppColors.secondary,
        onCreateWhatsApp,
      ),
      (
        'Create Call Automation',
        Icons.phone_callback_outlined,
        AppColors.warning,
        onCreateCall,
      ),
      (
        'View Activity',
        Icons.history_rounded,
        AppColors.textPrimary,
        onViewActivity,
      ),
    ];

    return TwoColumnGrid(
      children: actions.map((item) {
        final (label, icon, color, onTap) = item;
        return AppCard(
          onTap: onTap,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: AppColors.textPrimary,
                      ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

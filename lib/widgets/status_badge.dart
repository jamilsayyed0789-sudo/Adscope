import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

enum StatusBadgeVariant {
  success,
  warning,
  error,
  primary,
  secondary,
  neutral,
}

/// Compact pill badge for displaying automation, delivery, or account status.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.variant = StatusBadgeVariant.neutral,
    this.icon,
  });

  final String label;
  final StatusBadgeVariant variant;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _colorsForVariant(variant);
    final resolvedIcon = icon ?? _defaultIconForVariant(variant);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (resolvedIcon != null) ...[
            Icon(resolvedIcon, size: 13, color: fg),
            const SizedBox(width: AppSpacing.xs),
          ],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  IconData? _defaultIconForVariant(StatusBadgeVariant variant) {
    return switch (variant) {
      StatusBadgeVariant.success => Icons.check_circle_outline_rounded,
      StatusBadgeVariant.warning => Icons.warning_amber_rounded,
      StatusBadgeVariant.error => Icons.error_outline_rounded,
      _ => null,
    };
  }

  (Color, Color) _colorsForVariant(StatusBadgeVariant variant) {
    return switch (variant) {
      StatusBadgeVariant.success => (
          AppColors.successContainer,
          AppColors.onSuccessContainer,
        ),
      StatusBadgeVariant.warning => (
          AppColors.warningContainer,
          AppColors.onWarningContainer,
        ),
      StatusBadgeVariant.error => (
          AppColors.errorContainer,
          AppColors.onErrorContainer,
        ),
      StatusBadgeVariant.primary => (
          AppColors.primaryContainer,
          AppColors.onPrimaryContainer,
        ),
      StatusBadgeVariant.secondary => (
          AppColors.secondaryContainer,
          AppColors.onSecondaryContainer,
        ),
      StatusBadgeVariant.neutral => (
          AppColors.surfaceElevated,
          AppColors.textSecondary,
        ),
    };
  }
}

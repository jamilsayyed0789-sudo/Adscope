import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../../automations/domain/unified_automation_models.dart';
import '../domain/activity_models.dart';
import 'activity_controller.dart';

/// Activity execution detail screen faithful to Stitch 7.2_activity_details.
class ActivityDetailsScreen extends StatelessWidget {
  const ActivityDetailsScreen({
    super.key,
    required this.controller,
    required this.eventId,
  });

  final ActivityController controller;
  final String eventId;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final item = controller.findById(eventId);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Activity Details')),
      body: SafeArea(
        child: item == null
            ? AppEmptyState(
                icon: Icons.history_rounded,
                title: 'Event Not Found',
                description: 'This activity log could not be located.',
                actionLabel: 'Back',
                onAction: () => Navigator.of(context).pop(),
              )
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
                              children: [
                                Expanded(
                                  child: Text(
                                    item.eventType,
                                    style: textTheme.headlineSmall,
                                  ),
                                ),
                                StatusBadge(
                                  label: item.statusLabel,
                                  variant: switch (item.status) {
                                    ActivityExecutionStatus.successful =>
                                      StatusBadgeVariant.success,
                                    ActivityExecutionStatus.failed =>
                                      StatusBadgeVariant.error,
                                    ActivityExecutionStatus.pending =>
                                      StatusBadgeVariant.warning,
                                    ActivityExecutionStatus.skipped =>
                                      StatusBadgeVariant.neutral,
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            const Divider(),
                            const SizedBox(height: AppSpacing.md),
                            _Row(label: 'Event ID', value: item.eventId),
                            const SizedBox(height: AppSpacing.sm),
                            _Row(label: 'Channel', value: item.channelLabel),
                            const SizedBox(height: AppSpacing.sm),
                            _Row(
                              label: 'Customer Number',
                              value: item.maskedCustomerNumber,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            _Row(label: 'Automation Rule', value: item.ruleName),
                            const SizedBox(height: AppSpacing.sm),
                            _Row(
                              label: 'Trigger',
                              value: item.triggerDescription,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            _Row(
                              label: 'Timestamp',
                              value: item.timestampLabel,
                            ),
                            if (item.externalReferenceId != null &&
                                item.externalReferenceId!.isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.sm),
                              _Row(
                                label: 'Provider Reference ID',
                                value: item.externalReferenceId!,
                              ),
                            ],
                            if (item.errorCode != null &&
                                item.errorCode!.isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.sm),
                              _Row(
                                label: 'Error Code',
                                value: item.errorCode!,
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Response Action',
                              style: textTheme.titleMedium,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              item.automatedResponse,
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (item.failureReason != null) ...[
                        const SizedBox(height: AppSpacing.lg),
                        AppCard(
                          backgroundColor: AppColors.errorContainer,
                          borderColor: AppColors.error.withValues(alpha: 0.5),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Failure Reason',
                                style: textTheme.titleSmall?.copyWith(
                                  color: AppColors.onErrorContainer,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.failureReason!,
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.onErrorContainer,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.xl),
                      AppPrimaryButton(
                        label: 'View Automation Rule',
                        icon: Icons.rule_rounded,
                        onPressed: () {
                          final route = switch (item.channel) {
                            UnifiedChannel.sms => AppRoutes.smsRulesList,
                            UnifiedChannel.whatsapp =>
                              AppRoutes.whatsappRulesList,
                            UnifiedChannel.call => AppRoutes.callRulesList,
                          };
                          Navigator.of(context).pushNamed(route);
                        },
                      ),
                      if (item.failureReason != null) ...[
                        const SizedBox(height: AppSpacing.md),
                        AppSecondaryButton(
                          label: 'Retry Delivery (Demo Preview)',
                          icon: Icons.refresh_rounded,
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Retry queued in UI preview. Live delivery requires backend/device integration.',
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(width: AppSpacing.md),
        Flexible(
          child: Text(
            value,
            style: Theme.of(context).textTheme.titleSmall,
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../domain/unified_automation_models.dart';
import 'unified_automations_controller.dart';

/// Unified Automation Details screen faithful to Stitch 6.2_automation_details.
class AutomationDetailsScreen extends StatelessWidget {
  const AutomationDetailsScreen({
    super.key,
    required this.controller,
    required this.ruleId,
  });

  final UnifiedAutomationsController controller;
  final String ruleId;

  Future<void> _confirmDelete(
    BuildContext context,
    UnifiedAutomationRule rule,
  ) async {
    final confirmed = await showAppConfirmationDialog(
      context,
      title: 'Delete Automation',
      message: 'Delete "${rule.name}"? This action cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    controller.deleteRule(rule.id);
    Navigator.of(context).pop();
  }

  void _openEdit(BuildContext context, UnifiedAutomationRule rule) {
    Navigator.of(context).pushNamed(
      AppRoutes.automationBuilder,
      arguments: rule,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Automation Details')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final rule = controller.findById(ruleId);
            if (rule == null) {
              return AppEmptyState(
                icon: Icons.bolt_outlined,
                title: 'Automation Not Found',
                description: 'This rule may have been deleted.',
                actionLabel: 'Back',
                onAction: () => Navigator.of(context).pop(),
              );
            }

            return SingleChildScrollView(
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
                                  rule.name,
                                  style: textTheme.headlineSmall,
                                ),
                              ),
                              StatusBadge(
                                label: switch (rule.status) {
                                  UnifiedRuleStatus.active => 'Active',
                                  UnifiedRuleStatus.inactive => 'Inactive',
                                  UnifiedRuleStatus.failed => 'Failed',
                                },
                                variant: switch (rule.status) {
                                  UnifiedRuleStatus.active =>
                                    StatusBadgeVariant.success,
                                  UnifiedRuleStatus.inactive =>
                                    StatusBadgeVariant.warning,
                                  UnifiedRuleStatus.failed =>
                                    StatusBadgeVariant.error,
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              rule.isActive ? 'Disable Rule' : 'Enable Rule',
                            ),
                            value: rule.isActive,
                            onChanged: (v) =>
                                controller.toggleRule(rule.id, v),
                          ),
                          const Divider(),
                          const SizedBox(height: AppSpacing.md),
                          _DetailRow(
                            label: 'Channel',
                            value: rule.channelLabel,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _DetailRow(
                            label: 'Trigger Type',
                            value: rule.triggerType,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _DetailRow(
                            label: 'Conditions',
                            value: rule.triggerConditions,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _DetailRow(
                            label: 'Created',
                            value: rule.createdDateLabel,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _DetailRow(
                            label: 'Last Execution',
                            value: rule.lastExecutionLabel,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Execution Statistics',
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            children: [
                              Expanded(
                                child: _StatMini(
                                  label: 'Total',
                                  value: '${rule.totalExecutions}',
                                ),
                              ),
                              Expanded(
                                child: _StatMini(
                                  label: 'Success',
                                  value: '${rule.successExecutions}',
                                  color: AppColors.success,
                                ),
                              ),
                              Expanded(
                                child: _StatMini(
                                  label: 'Failed',
                                  value: '${rule.failedExecutions}',
                                  color: AppColors.error,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Configured Response',
                            style: textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            rule.configuredResponse,
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AppPrimaryButton(
                      label: 'Edit Rule',
                      icon: Icons.edit_outlined,
                      onPressed: () => _openEdit(context, rule),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppSecondaryButton(
                      label: 'Delete Rule',
                      icon: Icons.delete_outline_rounded,
                      isDestructive: true,
                      onPressed: () => _confirmDelete(context, rule),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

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

class _StatMini extends StatelessWidget {
  const _StatMini({
    required this.label,
    required this.value,
    this.color = AppColors.textPrimary,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(color: color),
        ),
      ],
    );
  }
}

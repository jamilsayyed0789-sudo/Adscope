import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../domain/sms_models.dart';
import 'sms_controller.dart';

/// Detailed view of a single SMS automation rule (Stitch 3.6).
class SmsAutomationDetailsScreen extends StatelessWidget {
  const SmsAutomationDetailsScreen({
    super.key,
    required this.controller,
    required this.ruleId,
  });

  final SmsController controller;
  final String ruleId;

  SmsAutomationRule? _findRule() {
    for (final rule in controller.rules) {
      if (rule.id == ruleId) return rule;
    }
    return null;
  }

  Future<void> _confirmDelete(
    BuildContext context,
    SmsAutomationRule rule,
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
            final rule = _findRule();
            if (rule == null) {
              return AppEmptyState(
                icon: Icons.sms_outlined,
                title: 'Rule Not Found',
                description: 'This SMS automation rule may have been deleted.',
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
                                label: rule.isActive ? 'Active' : 'Paused',
                                variant: rule.isActive
                                    ? StatusBadgeVariant.success
                                    : StatusBadgeVariant.warning,
                              ),
                            ],
                          ),
                          if (rule.description.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.xs),
                            Text(rule.description, style: textTheme.bodySmall),
                          ],
                          const SizedBox(height: AppSpacing.lg),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Rule Enabled'),
                            value: rule.isActive,
                            onChanged: (v) =>
                                controller.toggleRule(rule.id, v),
                          ),
                          const Divider(),
                          const SizedBox(height: AppSpacing.md),
                          _DetailRow(
                            label: 'Trigger Type',
                            value: rule.triggerLabel,
                          ),
                          if (rule.triggerType == SmsTriggerType.keywordMatch &&
                              rule.keyword.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.sm),
                            _DetailRow(
                              label: 'Keyword',
                              value: rule.keyword,
                            ),
                          ],
                          const SizedBox(height: AppSpacing.sm),
                          _DetailRow(
                            label: 'Replies Sent',
                            value: '${rule.repliesCount}',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Automated Reply', style: textTheme.titleMedium),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            rule.replyMessage,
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
                      onPressed: () => Navigator.of(context).pushNamed(
                        AppRoutes.smsCreateRule,
                        arguments: rule,
                      ),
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
      children: [
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
      ],
    );
  }
}

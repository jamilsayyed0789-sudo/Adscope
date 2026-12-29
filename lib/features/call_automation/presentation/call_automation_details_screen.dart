import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../domain/call_models.dart';
import 'call_controller.dart';

/// Call automation rule detail screen (Stitch 5.7).
class CallAutomationDetailsScreen extends StatelessWidget {
  const CallAutomationDetailsScreen({
    super.key,
    required this.controller,
    required this.ruleId,
  });

  final CallController controller;
  final String ruleId;

  CallAutomationRule? _findRule() {
    for (final rule in controller.rules) {
      if (rule.id == ruleId) return rule;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Rule Details')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final rule = _findRule();
            if (rule == null) {
              return AppEmptyState(
                icon: Icons.call_outlined,
                title: 'Rule Not Found',
                description: 'This call automation rule may have been deleted.',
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
                          const SizedBox(height: AppSpacing.md),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Automation Enabled'),
                            value: rule.isActive,
                            onChanged: (v) =>
                                controller.toggleRule(rule.id, v),
                          ),
                          const Divider(),
                          const SizedBox(height: AppSpacing.md),
                          _Row(label: 'Call Event', value: rule.eventLabel),
                          const SizedBox(height: AppSpacing.sm),
                          _Row(
                            label: 'Response Action',
                            value: rule.channelLabel,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _Row(
                            label: 'Triggers Executed',
                            value: '${rule.triggersCount}',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Response Message', style: textTheme.titleMedium),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            rule.responseMessage,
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
                        AppRoutes.callCreateRule,
                        arguments: rule,
                      ),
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

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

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

import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../domain/call_models.dart';
import 'call_controller.dart';

/// List of Call Automation rules with toggle, edit, and delete (Stitch 5.4).
class CallAutomationListScreen extends StatelessWidget {
  const CallAutomationListScreen({
    super.key,
    required this.controller,
  });

  final CallController controller;

  Future<void> _confirmDelete(
    BuildContext context,
    CallAutomationRule rule,
  ) async {
    final confirmed = await showAppConfirmationDialog(
      context,
      title: 'Delete Call Rule',
      message: 'Delete "${rule.name}"? This action cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed) return;
    controller.deleteRule(rule.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Call Automations'),
        actions: [
          IconButton(
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.callEventTypes),
            tooltip: 'Create Call Rule',
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final rules = controller.rules;
            if (rules.isEmpty) {
              return ResponsiveBody(
                child: AppEmptyState(
                  icon: Icons.call_outlined,
                  title: 'No Call Automations',
                  description:
                      'Create a missed call, rejected call, or incoming call rule.',
                  actionLabel: 'Create Call Automation',
                  onAction: () =>
                      Navigator.of(context).pushNamed(AppRoutes.callEventTypes),
                ),
              );
            }

            return ListView(
              padding: EdgeInsets.zero,
              children: [
                ResponsiveBody(
                  child: Column(
                    children: [
                      for (final rule in rules) ...[
                        AppCard(
                          onTap: () => Navigator.of(context).pushNamed(
                            AppRoutes.callRuleDetails,
                            arguments: rule.id,
                          ),
                          borderColor: AppColors.borderSubtle,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          rule.name,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium,
                                        ),
                                        Text(
                                          '${rule.eventLabel} · ${rule.channelLabel}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Switch(
                                    value: rule.isActive,
                                    onChanged: (v) =>
                                        controller.toggleRule(rule.id, v),
                                    activeThumbColor: AppColors.textPrimary,
                                    activeTrackColor: AppColors.primary,
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                rule.responseMessage,
                                style: Theme.of(context).textTheme.bodySmall,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              const Divider(),
                              const SizedBox(height: AppSpacing.sm),
                              Row(
                                children: [
                                  StatusBadge(
                                    label: rule.isActive ? 'Active' : 'Paused',
                                    variant: rule.isActive
                                        ? StatusBadgeVariant.success
                                        : StatusBadgeVariant.warning,
                                  ),
                                  const Spacer(),
                                  TextButton.icon(
                                    onPressed: () =>
                                        Navigator.of(context).pushNamed(
                                      AppRoutes.callCreateRule,
                                      arguments: rule,
                                    ),
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 16,
                                    ),
                                    label: const Text('Edit'),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.secondary,
                                    ),
                                  ),
                                  TextButton.icon(
                                    onPressed: () =>
                                        _confirmDelete(context, rule),
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      size: 16,
                                    ),
                                    label: const Text('Delete'),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.error,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

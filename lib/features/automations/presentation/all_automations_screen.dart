import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../domain/unified_automation_models.dart';
import 'unified_automations_controller.dart';

/// Unified Automation Management tab faithful to Stitch 6.1_all_automations.
class AllAutomationsScreen extends StatefulWidget {
  const AllAutomationsScreen({
    super.key,
    required this.controller,
  });

  final UnifiedAutomationsController controller;

  @override
  State<AllAutomationsScreen> createState() => _AllAutomationsScreenState();
}

class _AllAutomationsScreenState extends State<AllAutomationsScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.controller.isLoading && widget.controller.allRules.isEmpty) {
      widget.controller.load();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _confirmDelete(UnifiedAutomationRule rule) async {
    final confirmed = await showAppConfirmationDialog(
      context,
      title: 'Delete Automation',
      message: 'Delete "${rule.name}"? This action cannot be undone.',
      confirmLabel: 'Delete',
      isDestructive: true,
    );
    if (!confirmed) return;
    widget.controller.deleteRule(rule.id);
  }

  void _openEdit(UnifiedAutomationRule rule) {
    Navigator.of(context).pushNamed(
      AppRoutes.automationBuilder,
      arguments: rule,
    );
  }

  (IconData icon, Color bg, Color fg) _channelVisuals(UnifiedChannel channel) {
    return switch (channel) {
      UnifiedChannel.sms => (
          Icons.sms_outlined,
          AppColors.primaryContainer,
          AppColors.onPrimaryContainer,
        ),
      UnifiedChannel.whatsapp => (
          Icons.chat_outlined,
          AppColors.secondaryContainer,
          AppColors.onSecondaryContainer,
        ),
      UnifiedChannel.call => (
          Icons.phone_in_talk_outlined,
          AppColors.warningContainer,
          AppColors.onWarningContainer,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        if (widget.controller.isLoading) {
          return const AppLoadingIndicator(
            message: 'Loading all automations...',
          );
        }

        final rules = widget.controller.filteredRules;

        return ListView(
          padding: EdgeInsets.zero,
          children: [
            ResponsiveBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppTextField(
                    controller: _searchController,
                    hintText: 'Search by name or trigger...',
                    prefixIcon: Icons.search_rounded,
                    onChanged: widget.controller.setSearchQuery,
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // 2x2 Summary Cards
                  TwoColumnGrid(
                    children: [
                      _SummaryCard(
                        label: 'Total Rules',
                        value: '${widget.controller.totalCount}',
                        color: AppColors.textPrimary,
                      ),
                      _SummaryCard(
                        label: 'Active Rules',
                        value: '${widget.controller.activeCount}',
                        color: AppColors.success,
                      ),
                      _SummaryCard(
                        label: 'Inactive Rules',
                        value: '${widget.controller.inactiveCount}',
                        color: AppColors.warning,
                      ),
                      _SummaryCard(
                        label: 'Failed Rules',
                        value: '${widget.controller.failedCount}',
                        color: AppColors.error,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),

                  AppPrimaryButton(
                    label: 'Create Automation',
                    icon: Icons.add_rounded,
                    onPressed: () => Navigator.of(context)
                        .pushNamed(AppRoutes.chooseAutomationType),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Filters: All, SMS, WhatsApp, Calls, Active, Inactive
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final entry in const [
                          (AutomationFilterTab.all, 'All'),
                          (AutomationFilterTab.sms, 'SMS'),
                          (AutomationFilterTab.whatsapp, 'WhatsApp'),
                          (AutomationFilterTab.calls, 'Calls'),
                          (AutomationFilterTab.active, 'Active'),
                          (AutomationFilterTab.inactive, 'Inactive'),
                        ]) ...[
                          ChoiceChip(
                            label: Text(entry.$2),
                            selected: widget.controller.selectedTab == entry.$1,
                            onSelected: (_) =>
                                widget.controller.setFilter(entry.$1),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  if (rules.isEmpty)
                    AppEmptyState(
                      icon: Icons.bolt_outlined,
                      title: 'No Automations Found',
                      description:
                          'Try clearing your search or create a new SMS, WhatsApp, or Call automation.',
                      actionLabel: 'Create Automation',
                      onAction: () => Navigator.of(context)
                          .pushNamed(AppRoutes.chooseAutomationType),
                    )
                  else
                    for (final rule in rules) ...[
                      Builder(
                        builder: (context) {
                          final (icon, bg, fg) = _channelVisuals(rule.channel);
                          return AppCard(
                            onTap: () => Navigator.of(context).pushNamed(
                              AppRoutes.automationDetails,
                              arguments: rule.id,
                            ),
                            borderColor: AppColors.borderSubtle,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: bg,
                                        borderRadius: BorderRadius.circular(
                                          AppSpacing.radiusMd,
                                        ),
                                      ),
                                      child: Icon(icon, color: fg, size: 20),
                                    ),
                                    const SizedBox(width: AppSpacing.md),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            rule.name,
                                            style: textTheme.titleMedium,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          Text(
                                            '${rule.channelLabel} · ${rule.triggerType}',
                                            style: textTheme.bodySmall?.copyWith(
                                              color: AppColors.secondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    StatusBadge(
                                      label: switch (rule.status) {
                                        UnifiedRuleStatus.active => 'Active',
                                        UnifiedRuleStatus.inactive =>
                                          'Inactive',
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
                                const Divider(),
                                const SizedBox(height: AppSpacing.sm),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Last: ${rule.lastExecutionLabel}',
                                        style: textTheme.bodySmall,
                                      ),
                                    ),
                                    Switch(
                                      value: rule.isActive,
                                      onChanged: (v) => widget.controller
                                          .toggleRule(rule.id, v),
                                      activeThumbColor: AppColors.textPrimary,
                                      activeTrackColor: AppColors.primary,
                                    ),
                                  ],
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    TextButton.icon(
                                      onPressed: () => _openEdit(rule),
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
                                      onPressed: () => _confirmDelete(rule),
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
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                  const SizedBox(height: AppSpacing.sm),
                  AppCard(
                    onTap: () => Navigator.of(context)
                        .pushNamed(AppRoutes.automationActivityStates),
                    borderColor: AppColors.borderSubtle,
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          color: AppColors.warning,
                          size: 20,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Text(
                            'View Empty & Error States',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(14),
      borderColor: AppColors.borderSubtle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: color,
                ),
          ),
        ],
      ),
    );
  }
}

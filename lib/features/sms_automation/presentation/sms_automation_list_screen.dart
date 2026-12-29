import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../domain/sms_models.dart';
import 'sms_controller.dart';

enum _RuleFilter { all, active, paused }

/// SMS automation rules list with search, filter, toggle, edit, and delete (Stitch 3.4).
class SmsAutomationListScreen extends StatefulWidget {
  const SmsAutomationListScreen({
    super.key,
    required this.controller,
  });

  final SmsController controller;

  @override
  State<SmsAutomationListScreen> createState() =>
      _SmsAutomationListScreenState();
}

class _SmsAutomationListScreenState extends State<SmsAutomationListScreen> {
  final _searchController = TextEditingController();
  _RuleFilter _filter = _RuleFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<SmsAutomationRule> _filteredRules(List<SmsAutomationRule> rules) {
    final query = _searchController.text.trim().toLowerCase();
    return rules.where((rule) {
      final matchesFilter = switch (_filter) {
        _RuleFilter.all => true,
        _RuleFilter.active => rule.isActive,
        _RuleFilter.paused => !rule.isActive,
      };
      final matchesQuery = query.isEmpty ||
          rule.name.toLowerCase().contains(query) ||
          rule.triggerLabel.toLowerCase().contains(query);
      return matchesFilter && matchesQuery;
    }).toList();
  }

  Future<void> _confirmDelete(SmsAutomationRule rule) async {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('SMS Rules'),
        actions: [
          IconButton(
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.smsCreateRule),
            tooltip: 'Create SMS Rule',
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            final filtered = _filteredRules(widget.controller.rules);

            return ListView(
              padding: EdgeInsets.zero,
              children: [
                ResponsiveBody(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppTextField(
                        controller: _searchController,
                        hintText: 'Search SMS rules...',
                        prefixIcon: Icons.search_rounded,
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        spacing: AppSpacing.sm,
                        children: [
                          ChoiceChip(
                            label: const Text('All'),
                            selected: _filter == _RuleFilter.all,
                            onSelected: (_) =>
                                setState(() => _filter = _RuleFilter.all),
                          ),
                          ChoiceChip(
                            label: const Text('Active'),
                            selected: _filter == _RuleFilter.active,
                            onSelected: (_) =>
                                setState(() => _filter = _RuleFilter.active),
                          ),
                          ChoiceChip(
                            label: const Text('Paused'),
                            selected: _filter == _RuleFilter.paused,
                            onSelected: (_) =>
                                setState(() => _filter = _RuleFilter.paused),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      if (filtered.isEmpty)
                        AppEmptyState(
                          icon: Icons.sms_outlined,
                          title: 'No SMS automations found',
                          description:
                              'Create a new SMS rule or clear your search filter.',
                          actionLabel: 'Create New Automation',
                          onAction: () => Navigator.of(context)
                              .pushNamed(AppRoutes.smsCreateRule),
                        )
                      else
                        for (final rule in filtered) ...[
                          AppCard(
                            onTap: () => Navigator.of(context).pushNamed(
                              AppRoutes.smsRuleDetails,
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
                                          const SizedBox(height: 2),
                                          Text(
                                            '${rule.triggerLabel} · ${rule.repliesCount} replies',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall,
                                          ),
                                        ],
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
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  rule.replyMessage,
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
                                      label:
                                          rule.isActive ? 'Active' : 'Paused',
                                      variant: rule.isActive
                                          ? StatusBadgeVariant.success
                                          : StatusBadgeVariant.warning,
                                    ),
                                    const Spacer(),
                                    TextButton.icon(
                                      onPressed: () => Navigator.of(context)
                                          .pushNamed(
                                        AppRoutes.smsCreateRule,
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

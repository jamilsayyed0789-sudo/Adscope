import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../domain/whatsapp_models.dart';
import 'whatsapp_controller.dart';

enum _WaRuleFilter { all, active, paused }

/// WhatsApp automation rules list with search, filter, toggle, edit, and delete (Stitch 4.5).
class WhatsappAutomationListScreen extends StatefulWidget {
  const WhatsappAutomationListScreen({
    super.key,
    required this.controller,
  });

  final WhatsappController controller;

  @override
  State<WhatsappAutomationListScreen> createState() =>
      _WhatsappAutomationListScreenState();
}

class _WhatsappAutomationListScreenState
    extends State<WhatsappAutomationListScreen> {
  final _searchController = TextEditingController();
  _WaRuleFilter _filter = _WaRuleFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<WhatsappAutomationRule> _filtered(List<WhatsappAutomationRule> rules) {
    final q = _searchController.text.trim().toLowerCase();
    return rules.where((r) {
      final matchesFilter = switch (_filter) {
        _WaRuleFilter.all => true,
        _WaRuleFilter.active => r.isActive,
        _WaRuleFilter.paused => !r.isActive,
      };
      final matchesQuery = q.isEmpty ||
          r.name.toLowerCase().contains(q) ||
          r.triggerLabel.toLowerCase().contains(q);
      return matchesFilter && matchesQuery;
    }).toList();
  }

  Future<void> _confirmDelete(WhatsappAutomationRule rule) async {
    final confirmed = await showAppConfirmationDialog(
      context,
      title: 'Delete WhatsApp Rule',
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
        title: const Text('WhatsApp Automations'),
        actions: [
          IconButton(
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.whatsappCreateRule),
            tooltip: 'Create Rule',
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            final rules = _filtered(widget.controller.rules);

            return ListView(
              padding: EdgeInsets.zero,
              children: [
                ResponsiveBody(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppTextField(
                        controller: _searchController,
                        hintText: 'Search WhatsApp rules...',
                        prefixIcon: Icons.search_rounded,
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        spacing: AppSpacing.sm,
                        children: [
                          ChoiceChip(
                            label: const Text('All'),
                            selected: _filter == _WaRuleFilter.all,
                            onSelected: (_) =>
                                setState(() => _filter = _WaRuleFilter.all),
                          ),
                          ChoiceChip(
                            label: const Text('Active'),
                            selected: _filter == _WaRuleFilter.active,
                            onSelected: (_) =>
                                setState(() => _filter = _WaRuleFilter.active),
                          ),
                          ChoiceChip(
                            label: const Text('Paused'),
                            selected: _filter == _WaRuleFilter.paused,
                            onSelected: (_) =>
                                setState(() => _filter = _WaRuleFilter.paused),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      if (rules.isEmpty)
                        AppEmptyState(
                          icon: Icons.chat_bubble_outline_rounded,
                          title: 'No WhatsApp Rules Found',
                          description:
                              'Create a new WhatsApp automation rule or adjust your filter.',
                          actionLabel: 'Create Automation',
                          onAction: () => Navigator.of(context)
                              .pushNamed(AppRoutes.whatsappCreateRule),
                        )
                      else
                        for (final rule in rules) ...[
                          AppCard(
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
                                      activeTrackColor: AppColors.secondary,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  rule.replyText,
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
                                        AppRoutes.whatsappCreateRule,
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

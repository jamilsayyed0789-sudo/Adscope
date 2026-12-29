import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../domain/call_models.dart';
import 'call_controller.dart';

/// Call Automation dashboard faithful to Stitch 5.1_call_automation_dashboard.
class CallDashboardScreen extends StatefulWidget {
  const CallDashboardScreen({
    super.key,
    required this.controller,
  });

  final CallController controller;

  @override
  State<CallDashboardScreen> createState() => _CallDashboardScreenState();
}

class _CallDashboardScreenState extends State<CallDashboardScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.controller.isLoading && widget.controller.rules.isEmpty) {
      widget.controller.load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Call Automation'),
            Text('Phone call event triggers', style: textTheme.bodySmall),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.callPermissions),
            tooltip: 'Call Permissions Settings',
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            if (widget.controller.isLoading) {
              return const AppLoadingIndicator(
                message: 'Loading call automation...',
              );
            }

            final stats = widget.controller.stats;
            final rules = widget.controller.rules;
            final history = widget.controller.history;
            final phonePermGranted =
                widget.controller.permissions[CallPermissionType.phoneState] ??
                    false;

            return ListView(
              padding: EdgeInsets.zero,
              children: [
                ResponsiveBody(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Status Card
                      AppCard(
                        borderColor: AppColors.secondary.withValues(alpha: 0.4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  widget.controller.activeRulesCount > 0
                                      ? 'Call Automation: Active'
                                      : 'Call Automation: Paused',
                                  style: textTheme.titleMedium,
                                ),
                                StatusBadge(
                                  label: widget.controller.activeRulesCount > 0
                                      ? 'Live'
                                      : 'Paused',
                                  variant:
                                      widget.controller.activeRulesCount > 0
                                          ? StatusBadgeVariant.success
                                          : StatusBadgeVariant.warning,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            const Divider(),
                            const SizedBox(height: AppSpacing.sm),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Android Permissions',
                                  style: textTheme.bodySmall,
                                ),
                                GestureDetector(
                                  onTap: () => Navigator.of(context)
                                      .pushNamed(AppRoutes.callPermissions),
                                  child: Text(
                                    phonePermGranted
                                        ? 'Granted'
                                        : 'Setup Required',
                                    style: textTheme.labelMedium?.copyWith(
                                      color: phonePermGranted
                                          ? AppColors.secondary
                                          : AppColors.warning,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: const Text('Auto-Send SIM SMS on Calls'),
                              subtitle: const Text(
                                'Reply via selected SIM for incoming, missed, rejected & outgoing calls',
                              ),
                              value: widget.controller.smsSendingAuthorized,
                              onChanged:
                                  widget.controller.setSmsSendingAuthorized,
                            ),
                            if (widget.controller.lastCallDiagnostic.isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                'Last Call Receiver Log: ${widget.controller.lastCallDiagnostic}',
                                style: textTheme.labelSmall?.copyWith(
                                  color: AppColors.secondary,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // 2x2 Summary Cards
                      TwoColumnGrid(
                        children: [
                          _CallMetricCard(
                            label: 'Total Call Events',
                            value: '${stats.totalCallEvents}',
                            color: AppColors.textPrimary,
                          ),
                          _CallMetricCard(
                            label: 'Active Rules',
                            value: '${widget.controller.activeRulesCount}',
                            color: AppColors.secondary,
                          ),
                          _CallMetricCard(
                            label: 'Successful Actions',
                            value: '${stats.successfulActions}',
                            color: AppColors.success,
                          ),
                          _CallMetricCard(
                            label: 'Failed Actions',
                            value: '${stats.failedActions}',
                            color: AppColors.error,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      AppPrimaryButton(
                        label: 'Create Call Automation',
                        icon: Icons.add_rounded,
                        onPressed: () => Navigator.of(context)
                            .pushNamed(AppRoutes.callEventTypes),
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Quick Links 2x2
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: AppSpacing.md,
                        mainAxisSpacing: AppSpacing.md,
                        childAspectRatio: 1.55,
                        children: [
                          _QuickTile(
                            icon: Icons.rule_rounded,
                            color: AppColors.secondary,
                            title: 'Automation List',
                            subtitle: '${rules.length} rules configured',
                            onTap: () => Navigator.of(context)
                                .pushNamed(AppRoutes.callRulesList),
                          ),
                          _QuickTile(
                            icon: Icons.verified_user_outlined,
                            color: AppColors.secondary,
                            title: 'Permissions',
                            subtitle: 'Phone, SMS & battery',
                            onTap: () => Navigator.of(context)
                                .pushNamed(AppRoutes.callPermissions),
                          ),
                          _QuickTile(
                            icon: Icons.history_rounded,
                            color: AppColors.secondary,
                            title: 'Event History',
                            subtitle: 'Call & reply logs',
                            onTap: () => Navigator.of(context)
                                .pushNamed(AppRoutes.callHistory),
                          ),
                          _QuickTile(
                            icon: Icons.info_outline_rounded,
                            color: AppColors.warning,
                            title: 'Error States',
                            subtitle: 'Alerts & empty views',
                            onTap: () => Navigator.of(context)
                                .pushNamed(AppRoutes.callStates),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xl),

                      // Active Automation Rules
                      SectionHeading(
                        title: 'Active Automation Rules',
                        actionLabel: 'View All',
                        onAction: () => Navigator.of(context)
                            .pushNamed(AppRoutes.callRulesList),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppCard(
                        padding: EdgeInsets.zero,
                        borderColor: AppColors.borderSubtle,
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: rules.take(3).length,
                          separatorBuilder: (_, _) => const Divider(),
                          itemBuilder: (_, index) {
                            final rule = rules[index];
                            return ListTile(
                              onTap: () => Navigator.of(context).pushNamed(
                                AppRoutes.callRuleDetails,
                                arguments: rule.id,
                              ),
                              title: Text(
                                rule.name,
                                style: textTheme.labelLarge,
                              ),
                              subtitle: Text(
                                '${rule.eventLabel} · ${rule.channelLabel}',
                                style: textTheme.bodySmall,
                              ),
                              trailing: StatusBadge(
                                label: rule.isActive ? 'Active' : 'Paused',
                                variant: rule.isActive
                                    ? StatusBadgeVariant.success
                                    : StatusBadgeVariant.warning,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),

                      // Recent Call Events
                      SectionHeading(
                        title: 'Recent Call Events',
                        actionLabel: 'History',
                        onAction: () => Navigator.of(context)
                            .pushNamed(AppRoutes.callHistory),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppCard(
                        padding: EdgeInsets.zero,
                        borderColor: AppColors.borderSubtle,
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: history.take(3).length,
                          separatorBuilder: (_, _) => const Divider(),
                          itemBuilder: (_, index) {
                            final log = history[index];
                            return Padding(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${log.eventLabel} · ${log.maskedNumber}',
                                          style: textTheme.labelMedium?.copyWith(
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        Text(
                                          '${log.responseAction} · ${log.dateTimeLabel}',
                                          style: textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  StatusBadge(
                                    label: switch (log.status) {
                                      CallHistoryStatus.successful => 'Sent',
                                      CallHistoryStatus.failed => 'Failed',
                                      CallHistoryStatus.skipped => 'Skipped',
                                    },
                                    variant: switch (log.status) {
                                      CallHistoryStatus.successful =>
                                        StatusBadgeVariant.success,
                                      CallHistoryStatus.failed =>
                                        StatusBadgeVariant.error,
                                      CallHistoryStatus.skipped =>
                                        StatusBadgeVariant.neutral,
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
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

class _CallMetricCard extends StatelessWidget {
  const _CallMetricCard({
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
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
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

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      borderColor: AppColors.borderSubtle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../domain/sms_models.dart';
import 'sms_controller.dart';

/// SMS Automation dashboard faithful to Stitch 3.1_sms_dashboard.
class SmsDashboardScreen extends StatefulWidget {
  const SmsDashboardScreen({
    super.key,
    required this.controller,
  });

  final SmsController controller;

  @override
  State<SmsDashboardScreen> createState() => _SmsDashboardScreenState();
}

class _SmsDashboardScreenState extends State<SmsDashboardScreen> {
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
        title: const Row(
          children: [
            Icon(Icons.sms_outlined, color: AppColors.secondary, size: 22),
            SizedBox(width: AppSpacing.sm),
            Text('SMS Automation'),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.smsPermissions),
            tooltip: 'SMS Permissions & Settings',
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
                message: 'Loading SMS automation...',
              );
            }

            final stats = widget.controller.stats;
            final rules = widget.controller.rules;
            final logs = widget.controller.logs;

            return ListView(
              padding: EdgeInsets.zero,
              children: [
                ResponsiveBody(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Status & Usage Card
                      AppCard(
                        borderColor: AppColors.borderSubtle,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'SMS Automation Status',
                                      style: textTheme.bodySmall,
                                    ),
                                    Text(
                                      widget.controller.activeRulesCount > 0
                                          ? 'Active'
                                          : 'Paused',
                                      style: textTheme.titleLarge,
                                    ),
                                  ],
                                ),
                                StatusBadge(
                                  label: widget.controller.activeRulesCount > 0
                                      ? 'Running'
                                      : 'Paused',
                                  variant:
                                      widget.controller.activeRulesCount > 0
                                          ? StatusBadgeVariant.success
                                          : StatusBadgeVariant.warning,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Monthly SMS Usage',
                                  style: textTheme.bodySmall,
                                ),
                                Text(
                                  '${stats.smsSent} / ${stats.monthlyLimit}',
                                  style: textTheme.labelMedium,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusFull),
                              child: LinearProgressIndicator(
                                value: stats.usageProgress,
                                minHeight: 9,
                                backgroundColor: AppColors.surfaceElevated,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.secondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // 2x2 Summary Cards
                      TwoColumnGrid(
                        children: [
                          _SmsMetricCard(
                            label: 'Total SMS Usage',
                            value: '${stats.smsSent}',
                            valueColor: AppColors.textPrimary,
                          ),
                          _SmsMetricCard(
                            label: 'Active Rules',
                            value: '${widget.controller.activeRulesCount}',
                            valueColor: AppColors.secondary,
                          ),
                          _SmsMetricCard(
                            label: 'Successful Replies',
                            value: '${stats.successfulReplies}',
                            valueColor: AppColors.success,
                          ),
                          _SmsMetricCard(
                            label: 'Failed Replies',
                            value: '${stats.failedReplies}',
                            valueColor: AppColors.error,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Primary Actions
                      AppPrimaryButton(
                        label: 'Create New Automation',
                        icon: Icons.add_rounded,
                        onPressed: () => Navigator.of(context)
                            .pushNamed(AppRoutes.smsCreateRule),
                      ),
                      const SizedBox(height: AppSpacing.sm + 2),
                      AppSecondaryButton(
                        label: 'SIM & Auto-Reply Settings',
                        icon: Icons.sim_card_outlined,
                        onPressed: () => Navigator.of(context)
                            .pushNamed(AppRoutes.simSmsSettings),
                      ),
                      const SizedBox(height: AppSpacing.sm + 2),
                      Row(
                        children: [
                          Expanded(
                            child: AppSecondaryButton(
                              label: 'All Rules (${rules.length})',
                              icon: Icons.list_alt_rounded,
                              onPressed: () => Navigator.of(context)
                                  .pushNamed(AppRoutes.smsRulesList),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm + 2),
                          Expanded(
                            child: AppSecondaryButton(
                              label: 'SMS States',
                              icon: Icons.info_outline_rounded,
                              onPressed: () => Navigator.of(context)
                                  .pushNamed(AppRoutes.smsStates),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xl),

                      // Active & Paused Rules
                      SectionHeading(
                        title: 'Active & Paused Rules',
                        actionLabel: 'Manage',
                        onAction: () => Navigator.of(context)
                            .pushNamed(AppRoutes.smsRulesList),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (rules.isEmpty)
                        const AppEmptyState(
                          icon: Icons.sms_outlined,
                          title: 'No SMS Rules Yet',
                          description:
                              'Create an incoming SMS or keyword rule to start automating replies.',
                        )
                      else
                        for (final rule in rules.take(3)) ...[
                          AppCard(
                            onTap: () => Navigator.of(context).pushNamed(
                              AppRoutes.smsRuleDetails,
                              arguments: rule.id,
                            ),
                            borderColor: AppColors.borderSubtle,
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        rule.name,
                                        style: textTheme.titleMedium,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${rule.triggerLabel} · ${rule.repliesCount} replies',
                                        style: textTheme.bodySmall,
                                      ),
                                    ],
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
                          ),
                          const SizedBox(height: AppSpacing.sm + 2),
                        ],
                      const SizedBox(height: AppSpacing.lg),

                      // Recent SMS Activity
                      SectionHeading(
                        title: 'Recent SMS Activity',
                        actionLabel: 'View All',
                        onAction: () => Navigator.of(context)
                            .pushNamed(AppRoutes.smsActivityHistory),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppCard(
                        padding: EdgeInsets.zero,
                        borderColor: AppColors.borderSubtle,
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: logs.take(3).length,
                          separatorBuilder: (_, _) => const Divider(),
                          itemBuilder: (_, index) {
                            final log = logs[index];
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
                                          log.ruleName,
                                          style: textTheme.labelMedium?.copyWith(
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${log.maskedCustomerNumber} · ${log.dateTimeLabel}',
                                          style: textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  StatusBadge(
                                    label: switch (log.status) {
                                      SmsActivityStatus.successful => 'Sent',
                                      SmsActivityStatus.delivered =>
                                        'Delivered',
                                      SmsActivityStatus.pending => 'Pending',
                                      SmsActivityStatus.failed => 'Failed',
                                    },
                                    variant: switch (log.status) {
                                      SmsActivityStatus.successful ||
                                      SmsActivityStatus.delivered =>
                                        StatusBadgeVariant.success,
                                      SmsActivityStatus.pending =>
                                        StatusBadgeVariant.warning,
                                      SmsActivityStatus.failed =>
                                        StatusBadgeVariant.error,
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

class _SmsMetricCard extends StatelessWidget {
  const _SmsMetricCard({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  final String label;
  final String value;
  final Color valueColor;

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
                  color: valueColor,
                ),
          ),
        ],
      ),
    );
  }
}

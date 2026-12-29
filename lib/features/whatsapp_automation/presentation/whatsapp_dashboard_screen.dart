import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../domain/whatsapp_models.dart';
import 'whatsapp_controller.dart';

/// WhatsApp Business Platform dashboard faithful to Stitch 4.1.
class WhatsappDashboardScreen extends StatefulWidget {
  const WhatsappDashboardScreen({
    super.key,
    required this.controller,
  });

  final WhatsappController controller;

  @override
  State<WhatsappDashboardScreen> createState() =>
      _WhatsappDashboardScreenState();
}

class _WhatsappDashboardScreenState extends State<WhatsappDashboardScreen> {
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
            const Text('WhatsApp Automation'),
            Text(
              'Official Meta Business Platform',
              style: textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.whatsappConnection),
            tooltip: 'WhatsApp Settings',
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
                message: 'Loading WhatsApp workspace...',
              );
            }

            final account = widget.controller.account;
            final usage = widget.controller.usage;
            final isConnected =
                account.status == WhatsappConnectionStatus.connectedDemo;

            return ListView(
              padding: EdgeInsets.zero,
              children: [
                ResponsiveBody(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Connection status card
                      AppCard(
                        borderColor: isConnected
                            ? AppColors.secondary.withValues(alpha: 0.5)
                            : AppColors.borderSubtle,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    isConnected
                                        ? 'Connection: Connected (Demo)'
                                        : 'Connection: Not Connected',
                                    style: textTheme.titleMedium,
                                  ),
                                ),
                                StatusBadge(
                                  label: isConnected ? 'Demo Live' : 'Setup Needed',
                                  variant: isConnected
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
                                  'Business Number',
                                  style: textTheme.bodySmall,
                                ),
                                Text(
                                  account.maskedPhoneNumber,
                                  style: textTheme.labelMedium?.copyWith(
                                    color: AppColors.secondary,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Summary cards
                      TwoColumnGrid(
                        children: [
                          _WaMetricCard(
                            label: 'Messages Sent',
                            value: '${usage.totalMessages}',
                            color: AppColors.textPrimary,
                          ),
                          _WaMetricCard(
                            label: 'Successful Replies',
                            value: '${usage.successfulReplies}',
                            color: AppColors.success,
                          ),
                          _WaMetricCard(
                            label: 'Active Rules',
                            value: '${widget.controller.activeRulesCount}',
                            color: AppColors.secondary,
                          ),
                          _WaMetricCard(
                            label: 'Failed Messages',
                            value: '${usage.failedMessages}',
                            color: AppColors.error,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      AppPrimaryButton(
                        label: 'Create Automation',
                        icon: Icons.add_rounded,
                        onPressed: () => Navigator.of(context)
                            .pushNamed(AppRoutes.whatsappCreateRule),
                      ),
                      const SizedBox(height: AppSpacing.sm + 2),
                      AppSecondaryButton(
                        label: 'Manage Account',
                        icon: Icons.link_rounded,
                        onPressed: () => Navigator.of(context)
                            .pushNamed(AppRoutes.whatsappConnection),
                      ),
                      const SizedBox(height: AppSpacing.xl),

                      const SectionHeading(title: 'WhatsApp Workspace'),
                      const SizedBox(height: AppSpacing.md),
                      TwoColumnGrid(
                        children: [
                          _WorkspaceTile(
                            icon: Icons.rule_rounded,
                            title: 'Automation Rules',
                            subtitle:
                                '${widget.controller.rules.length} configured',
                            onTap: () => Navigator.of(context)
                                .pushNamed(AppRoutes.whatsappRulesList),
                          ),
                          _WorkspaceTile(
                            icon: Icons.description_outlined,
                            title: 'Templates',
                            subtitle:
                                '${widget.controller.templates.length} templates',
                            onTap: () => Navigator.of(context)
                                .pushNamed(AppRoutes.whatsappTemplates),
                          ),
                          _WorkspaceTile(
                            icon: Icons.history_rounded,
                            title: 'Message History',
                            subtitle: 'Sent, read & failed',
                            onTap: () => Navigator.of(context)
                                .pushNamed(AppRoutes.whatsappHistory),
                          ),
                          _WorkspaceTile(
                            icon: Icons.payments_outlined,
                            title: 'Usage & Billing',
                            subtitle: 'Meta charges & quota',
                            onTap: () => Navigator.of(context)
                                .pushNamed(AppRoutes.whatsappUsage),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppCard(
                        onTap: () => Navigator.of(context)
                            .pushNamed(AppRoutes.whatsappStates),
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
                                'View Connection & Template States',
                                style: textTheme.labelLarge,
                              ),
                            ),
                            const Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.textSecondary,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),

                      SectionHeading(
                        title: 'Recent WhatsApp Activity',
                        actionLabel: 'View All',
                        onAction: () => Navigator.of(context)
                            .pushNamed(AppRoutes.whatsappHistory),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppCard(
                        padding: EdgeInsets.zero,
                        borderColor: AppColors.borderSubtle,
                        child: ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: widget.controller.history.take(3).length,
                          separatorBuilder: (_, _) => const Divider(),
                          itemBuilder: (_, index) {
                            final log = widget.controller.history[index];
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
                                        Text(
                                          '${log.maskedCustomerNumber} · ${log.timestampLabel}',
                                          style: textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  StatusBadge(
                                    label: switch (log.status) {
                                      WhatsappMessageStatus.read => 'Read',
                                      WhatsappMessageStatus.delivered =>
                                        'Delivered',
                                      WhatsappMessageStatus.sent => 'Sent',
                                      WhatsappMessageStatus.failed => 'Failed',
                                    },
                                    variant: log.status ==
                                            WhatsappMessageStatus.failed
                                        ? StatusBadgeVariant.error
                                        : StatusBadgeVariant.success,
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

class _WaMetricCard extends StatelessWidget {
  const _WaMetricCard({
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

class _WorkspaceTile extends StatelessWidget {
  const _WorkspaceTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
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
          Icon(icon, color: AppColors.secondary, size: 20),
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

import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/utils/debouncer.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../../automations/domain/unified_automation_models.dart';
import '../domain/activity_models.dart';
import 'activity_controller.dart';

/// Unified cross-channel Activity History tab faithful to Stitch 7.1.
class ActivityHistoryScreen extends StatefulWidget {
  const ActivityHistoryScreen({
    super.key,
    required this.controller,
  });

  final ActivityController controller;

  @override
  State<ActivityHistoryScreen> createState() => _ActivityHistoryScreenState();
}

class _ActivityHistoryScreenState extends State<ActivityHistoryScreen> {
  final _searchController = TextEditingController();
  final _searchDebouncer = Debouncer(duration: const Duration(milliseconds: 300));

  @override
  void initState() {
    super.initState();
    if (widget.controller.isLoading && widget.controller.allRecords.isEmpty) {
      widget.controller.load();
    }
  }

  @override
  void dispose() {
    _searchDebouncer.dispose();
    _searchController.dispose();
    super.dispose();
  }

  (IconData icon, Color bg, Color fg) _visuals(UnifiedChannel channel) {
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
          Icons.phone_missed_outlined,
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
            message: 'Loading activity history...',
          );
        }

        final records = widget.controller.filteredRecords;
        final total = widget.controller.totalCount;
        final success = widget.controller.successCount;
        final rate = total == 0 ? 0.0 : (success / total) * 100;

        return ListView(
          padding: EdgeInsets.zero,
          children: [
            ResponsiveBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppTextField(
                    controller: _searchController,
                    hintText: 'Search phone, rule, or Event ID...',
                    prefixIcon: Icons.search_rounded,
                    onChanged: (value) => _searchDebouncer.run(
                      () => widget.controller.setSearchQuery(value),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Summary Cards
                  TwoColumnGrid(
                    children: [
                      _MetricCard(
                        label: 'Total Events',
                        value: '$total',
                        color: AppColors.textPrimary,
                      ),
                      _MetricCard(
                        label: 'Success Rate',
                        value: '${rate.toStringAsFixed(1)}%',
                        color: AppColors.secondary,
                      ),
                      _MetricCard(
                        label: 'Successful',
                        value: '$success',
                        color: AppColors.success,
                      ),
                      _MetricCard(
                        label: 'Failed',
                        value: '${widget.controller.failedCount}',
                        color: AppColors.error,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Channel Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: const Text('All'),
                          selected: widget.controller.channelFilter == null,
                          onSelected: (_) =>
                              widget.controller.setChannelFilter(null),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        ChoiceChip(
                          label: const Text('SMS'),
                          selected: widget.controller.channelFilter ==
                              UnifiedChannel.sms,
                          onSelected: (_) => widget.controller
                              .setChannelFilter(UnifiedChannel.sms),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        ChoiceChip(
                          label: const Text('WhatsApp'),
                          selected: widget.controller.channelFilter ==
                              UnifiedChannel.whatsapp,
                          onSelected: (_) => widget.controller
                              .setChannelFilter(UnifiedChannel.whatsapp),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        ChoiceChip(
                          label: const Text('Calls'),
                          selected: widget.controller.channelFilter ==
                              UnifiedChannel.call,
                          onSelected: (_) => widget.controller
                              .setChannelFilter(UnifiedChannel.call),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),

                  // Status, Date Range & Sort Controls
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      FilterChip(
                        label: const Text('Successful'),
                        selected: widget.controller.statusFilter ==
                            ActivityExecutionStatus.successful,
                        onSelected: (selected) =>
                            widget.controller.setStatusFilter(
                          selected ? ActivityExecutionStatus.successful : null,
                        ),
                      ),
                      FilterChip(
                        label: const Text('Failed'),
                        selected: widget.controller.statusFilter ==
                            ActivityExecutionStatus.failed,
                        onSelected: (selected) =>
                            widget.controller.setStatusFilter(
                          selected ? ActivityExecutionStatus.failed : null,
                        ),
                      ),
                      FilterChip(
                        label: const Text('Pending'),
                        selected: widget.controller.statusFilter ==
                            ActivityExecutionStatus.pending,
                        onSelected: (selected) =>
                            widget.controller.setStatusFilter(
                          selected ? ActivityExecutionStatus.pending : null,
                        ),
                      ),
                      FilterChip(
                        label: const Text('Skipped'),
                        selected: widget.controller.statusFilter ==
                            ActivityExecutionStatus.skipped,
                        onSelected: (selected) =>
                            widget.controller.setStatusFilter(
                          selected ? ActivityExecutionStatus.skipped : null,
                        ),
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.date_range_outlined, size: 16),
                        label: Text(
                          switch (widget.controller.dateRange) {
                            ActivityDateRange.allTime => 'All Time',
                            ActivityDateRange.today => 'Today',
                            ActivityDateRange.last7Days => 'Last 7 Days',
                          },
                        ),
                        onPressed: () {
                          final next = switch (widget.controller.dateRange) {
                            ActivityDateRange.allTime =>
                              ActivityDateRange.today,
                            ActivityDateRange.today =>
                              ActivityDateRange.last7Days,
                            ActivityDateRange.last7Days =>
                              ActivityDateRange.allTime,
                          };
                          widget.controller.setDateRange(next);
                        },
                      ),
                      ActionChip(
                        avatar: const Icon(Icons.sort_rounded, size: 16),
                        label: Text(
                          widget.controller.sortOrder ==
                                  ActivitySortOrder.newestFirst
                              ? 'Newest First'
                              : 'Oldest First',
                        ),
                        onPressed: () {
                          final next = widget.controller.sortOrder ==
                                  ActivitySortOrder.newestFirst
                              ? ActivitySortOrder.oldestFirst
                              : ActivitySortOrder.newestFirst;
                          widget.controller.setSortOrder(next);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  if (records.isEmpty)
                    const AppEmptyState(
                      icon: Icons.history_rounded,
                      title: 'No Activity Found',
                      description:
                          'Try clearing your search or adjusting the channel/status filters.',
                    )
                  else
                    for (final item in records) ...[
                      Builder(
                        builder: (context) {
                          final (icon, bg, fg) = _visuals(item.channel);
                          return AppCard(
                            onTap: () => Navigator.of(context).pushNamed(
                              AppRoutes.activityDetails,
                              arguments: item.eventId,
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
                                            item.eventType,
                                            style: textTheme.titleMedium,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          Text(
                                            item.maskedCustomerNumber,
                                            style:
                                                textTheme.bodySmall?.copyWith(
                                              color: AppColors.secondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    StatusBadge(
                                      label: item.statusLabel,
                                      variant: switch (item.status) {
                                        ActivityExecutionStatus.successful =>
                                          StatusBadgeVariant.success,
                                        ActivityExecutionStatus.failed =>
                                          StatusBadgeVariant.error,
                                        ActivityExecutionStatus.pending =>
                                          StatusBadgeVariant.warning,
                                        ActivityExecutionStatus.skipped =>
                                          StatusBadgeVariant.neutral,
                                      },
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  item.triggerDescription,
                                  style: textTheme.bodySmall,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                const Divider(),
                                const SizedBox(height: AppSpacing.sm),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Rule: ${item.ruleName}',
                                        style: textTheme.bodySmall,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Text(
                                      item.timestampLabel,
                                      style: textTheme.bodySmall,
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
                  if (widget.controller.hasMore) ...[
                    AppSecondaryButton(
                      label: 'Load More Activity',
                      isLoading: widget.controller.isLoadingMore,
                      onPressed: widget.controller.loadMore,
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

class _MetricCard extends StatelessWidget {
  const _MetricCard({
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

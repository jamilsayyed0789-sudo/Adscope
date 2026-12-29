import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../domain/call_models.dart';
import 'call_controller.dart';

/// Filterable Call Automation event history (Stitch 5.6).
class CallEventHistoryScreen extends StatefulWidget {
  const CallEventHistoryScreen({
    super.key,
    required this.controller,
  });

  final CallController controller;

  @override
  State<CallEventHistoryScreen> createState() => _CallEventHistoryScreenState();
}

class _CallEventHistoryScreenState extends State<CallEventHistoryScreen> {
  CallHistoryStatus? _filter;

  List<CallEventLog> _filtered(List<CallEventLog> items) {
    if (_filter == null) return items;
    return items.where((item) => item.status == _filter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Call Event History')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            final logs = _filtered(widget.controller.history);

            return ListView(
              padding: EdgeInsets.zero,
              children: [
                ResponsiveBody(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppSpacing.sm,
                        children: [
                          ChoiceChip(
                            label: const Text('All'),
                            selected: _filter == null,
                            onSelected: (_) => setState(() => _filter = null),
                          ),
                          ChoiceChip(
                            label: const Text('Successful'),
                            selected: _filter == CallHistoryStatus.successful,
                            onSelected: (_) => setState(
                              () => _filter = CallHistoryStatus.successful,
                            ),
                          ),
                          ChoiceChip(
                            label: const Text('Failed'),
                            selected: _filter == CallHistoryStatus.failed,
                            onSelected: (_) => setState(
                              () => _filter = CallHistoryStatus.failed,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      if (logs.isEmpty)
                        const AppEmptyState(
                          icon: Icons.history_rounded,
                          title: 'No Call Events',
                          description:
                              'No call automation events match the selected filter.',
                        )
                      else
                        for (final log in logs) ...[
                          AppCard(
                            borderColor: AppColors.borderSubtle,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${log.eventLabel} · ${log.maskedNumber}',
                                            style: textTheme.titleMedium,
                                          ),
                                          Text(
                                            log.dateTimeLabel,
                                            style: textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    StatusBadge(
                                      label: switch (log.status) {
                                        CallHistoryStatus.successful =>
                                          'Successful',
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
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  'Action: ${log.responseAction}',
                                  style: textTheme.bodySmall,
                                ),
                                if (log.failureReason != null) ...[
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    log.failureReason!,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: AppColors.error,
                                    ),
                                  ),
                                ],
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

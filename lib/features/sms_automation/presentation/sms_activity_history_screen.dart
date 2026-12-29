import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../domain/sms_models.dart';
import 'sms_controller.dart';

/// Filterable SMS automation execution history (Stitch 3.7).
class SmsActivityHistoryScreen extends StatefulWidget {
  const SmsActivityHistoryScreen({
    super.key,
    required this.controller,
  });

  final SmsController controller;

  @override
  State<SmsActivityHistoryScreen> createState() =>
      _SmsActivityHistoryScreenState();
}

class _SmsActivityHistoryScreenState extends State<SmsActivityHistoryScreen> {
  SmsActivityStatus? _selectedStatus;

  List<SmsActivityLog> _filteredLogs(List<SmsActivityLog> logs) {
    if (_selectedStatus == null) return logs;
    return logs.where((l) => l.status == _selectedStatus).toList();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('SMS Activity History')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            final logs = _filteredLogs(widget.controller.logs);

            return ListView(
              padding: EdgeInsets.zero,
              children: [
                ResponsiveBody(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            ChoiceChip(
                              label: const Text('All'),
                              selected: _selectedStatus == null,
                              onSelected: (_) =>
                                  setState(() => _selectedStatus = null),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            ChoiceChip(
                              label: const Text('Successful'),
                              selected:
                                  _selectedStatus == SmsActivityStatus.successful,
                              onSelected: (_) => setState(
                                () => _selectedStatus =
                                    SmsActivityStatus.successful,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            ChoiceChip(
                              label: const Text('Pending'),
                              selected:
                                  _selectedStatus == SmsActivityStatus.pending,
                              onSelected: (_) => setState(
                                () =>
                                    _selectedStatus = SmsActivityStatus.pending,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            ChoiceChip(
                              label: const Text('Failed'),
                              selected:
                                  _selectedStatus == SmsActivityStatus.failed,
                              onSelected: (_) => setState(
                                () =>
                                    _selectedStatus = SmsActivityStatus.failed,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      if (logs.isEmpty)
                        const AppEmptyState(
                          icon: Icons.history_rounded,
                          title: 'No SMS Activity',
                          description:
                              'No SMS automation logs match the selected filter.',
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
                                            log.ruleName,
                                            style: textTheme.titleMedium,
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${log.maskedCustomerNumber} · ${log.dateTimeLabel}'
                                            '${log.selectedSimLabel != null ? ' · ${log.selectedSimLabel}' : ''}',
                                            style: textTheme.bodySmall,
                                          ),
                                          if (log.failureReason != null &&
                                              log.failureReason!.isNotEmpty)
                                            Text(
                                              log.failureReason!,
                                              style: textTheme.labelSmall
                                                  ?.copyWith(
                                                color: AppColors.error,
                                              ),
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
                                const SizedBox(height: AppSpacing.md),
                                Text(
                                  'Received: "${log.receivedMessage}"',
                                  style: textTheme.bodySmall,
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  'Reply: ${log.automatedReply}',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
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

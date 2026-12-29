import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../domain/whatsapp_models.dart';
import 'whatsapp_controller.dart';

/// Filterable WhatsApp message delivery history (Stitch 4.7).
class WhatsappHistoryScreen extends StatefulWidget {
  const WhatsappHistoryScreen({
    super.key,
    required this.controller,
  });

  final WhatsappController controller;

  @override
  State<WhatsappHistoryScreen> createState() => _WhatsappHistoryScreenState();
}

class _WhatsappHistoryScreenState extends State<WhatsappHistoryScreen> {
  WhatsappMessageStatus? _filter;

  List<WhatsappMessageLog> _filtered(List<WhatsappMessageLog> items) {
    if (_filter == null) return items;
    return items.where((item) => item.status == _filter).toList();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Message History')),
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
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            ChoiceChip(
                              label: const Text('All'),
                              selected: _filter == null,
                              onSelected: (_) => setState(() => _filter = null),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            ChoiceChip(
                              label: const Text('Read'),
                              selected: _filter == WhatsappMessageStatus.read,
                              onSelected: (_) => setState(
                                () => _filter = WhatsappMessageStatus.read,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            ChoiceChip(
                              label: const Text('Delivered'),
                              selected:
                                  _filter == WhatsappMessageStatus.delivered,
                              onSelected: (_) => setState(
                                () => _filter = WhatsappMessageStatus.delivered,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            ChoiceChip(
                              label: const Text('Failed'),
                              selected: _filter == WhatsappMessageStatus.failed,
                              onSelected: (_) => setState(
                                () => _filter = WhatsappMessageStatus.failed,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      if (logs.isEmpty)
                        const AppEmptyState(
                          icon: Icons.history_rounded,
                          title: 'No Message History',
                          description:
                              'No WhatsApp message logs match the selected status.',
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
                                        WhatsappMessageStatus.failed =>
                                          'Failed',
                                      },
                                      variant: switch (log.status) {
                                        WhatsappMessageStatus.read ||
                                        WhatsappMessageStatus.delivered ||
                                        WhatsappMessageStatus.sent =>
                                          StatusBadgeVariant.success,
                                        WhatsappMessageStatus.failed =>
                                          StatusBadgeVariant.error,
                                      },
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  log.templateUsed != null
                                      ? '${log.messageType} · Template: ${log.templateUsed}'
                                      : log.messageType,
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

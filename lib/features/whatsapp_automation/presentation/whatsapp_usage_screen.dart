import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import 'whatsapp_controller.dart';

/// WhatsApp usage by Meta category and billing policy explanation (Stitch 4.8).
class WhatsappUsageScreen extends StatelessWidget {
  const WhatsappUsageScreen({
    super.key,
    required this.controller,
  });

  final WhatsappController controller;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final usage = controller.usage;
    final total = usage.totalMessages <= 0 ? 1 : usage.totalMessages;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Usage & Billing')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: AppCard(
                        borderColor: AppColors.borderSubtle,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Total Messages', style: textTheme.bodySmall),
                            const SizedBox(height: 4),
                            Text(
                              '${usage.totalMessages}',
                              style: textTheme.headlineMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: AppCard(
                        borderColor: AppColors.borderSubtle,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Est. Meta Charges',
                              style: textTheme.bodySmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              usage.estimatedChargesLabel,
                              style: textTheme.headlineMedium?.copyWith(
                                color: AppColors.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                AppCard(
                  borderColor: AppColors.borderSubtle,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Monthly Usage by Category',
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _CategoryBar(
                        label: 'Service messages',
                        count: usage.serviceMessages,
                        total: total,
                        color: AppColors.secondary,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _CategoryBar(
                        label: 'Utility messages',
                        count: usage.utilityMessages,
                        total: total,
                        color: AppColors.primary,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _CategoryBar(
                        label: 'Marketing messages',
                        count: usage.marketingMessages,
                        total: total,
                        color: AppColors.warning,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _CategoryBar(
                        label: 'Failed messages',
                        count: usage.failedMessages,
                        total: total,
                        color: AppColors.error,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppCard(
                  borderColor: AppColors.borderSubtle,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.receipt_long_outlined,
                            color: AppColors.secondary,
                            size: 20,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            'How Meta Billing Works',
                            style: textTheme.titleMedium,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Meta charges per delivered template message based on category (Marketing, Utility, Authentication) and recipient country. Customer-initiated Service replies within the 24-hour window are subject to Meta\'s current pricing policy.',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({
    required this.label,
    required this.count,
    required this.total,
    required this.color,
  });

  final String label;
  final int count;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final progress = (count / total).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            Text('$count', style: Theme.of(context).textTheme.labelMedium),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusFull),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: AppColors.surfaceElevated,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

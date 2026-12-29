import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../domain/subscription_models.dart';
import 'subscription_controller.dart';

/// Dummy invoice detail & download preview screen.
class InvoiceDetailsScreen extends StatelessWidget {
  const InvoiceDetailsScreen({
    super.key,
    required this.controller,
    required this.invoiceNumber,
  });

  final SubscriptionController controller;
  final String invoiceNumber;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final invoice = controller.findInvoice(invoiceNumber);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Invoice Details')),
      body: SafeArea(
        child: invoice == null
            ? AppEmptyState(
                icon: Icons.receipt_long_outlined,
                title: 'Invoice Not Found',
                description: 'Could not find invoice #$invoiceNumber.',
                actionLabel: 'Back',
                onAction: () => Navigator.of(context).pop(),
              )
            : SingleChildScrollView(
                child: ResponsiveBody(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '#${invoice.invoiceNumber}',
                                    style: textTheme.headlineSmall,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                StatusBadge(
                                  label: switch (invoice.status) {
                                    InvoiceStatus.paid => 'Paid (Sample)',
                                    InvoiceStatus.pending => 'Pending',
                                    InvoiceStatus.failed => 'Failed',
                                  },
                                  variant: switch (invoice.status) {
                                    InvoiceStatus.paid =>
                                      StatusBadgeVariant.success,
                                    InvoiceStatus.pending =>
                                      StatusBadgeVariant.warning,
                                    InvoiceStatus.failed =>
                                      StatusBadgeVariant.error,
                                  },
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            const Divider(),
                            const SizedBox(height: AppSpacing.md),
                            _Row(label: 'Date', value: invoice.dateLabel),
                            const SizedBox(height: AppSpacing.sm),
                            _Row(label: 'Plan', value: invoice.planName),
                            const SizedBox(height: AppSpacing.sm),
                            _Row(
                              label: 'Payment Method',
                              value: invoice.paymentMethodLabel,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            _Row(
                              label: 'Subtotal',
                              value: invoice.subtotalLabel,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            _Row(label: 'GST (18%)', value: invoice.taxLabel),
                            const SizedBox(height: AppSpacing.md),
                            const Divider(),
                            const SizedBox(height: AppSpacing.md),
                            _Row(label: 'Total', value: invoice.amountLabel),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      AppPrimaryButton(
                        label: 'Download PDF (Demo Preview)',
                        icon: Icons.download_outlined,
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'PDF invoice export will be connected to backend billing.',
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
      ],
    );
  }
}

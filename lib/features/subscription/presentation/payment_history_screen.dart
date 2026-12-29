import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../domain/subscription_models.dart';
import 'subscription_controller.dart';

/// Billing history & invoice list faithful to Stitch 8.3_payment_history.
class PaymentHistoryScreen extends StatelessWidget {
  const PaymentHistoryScreen({
    super.key,
    required this.controller,
  });

  final SubscriptionController controller;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Billing History')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final invoices = controller.invoices;
            if (invoices.isEmpty) {
              return const ResponsiveBody(
                child: AppEmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'No Invoices Yet',
                  description:
                      'Your subscription invoices and payment receipts will appear here.',
                ),
              );
            }

            return ListView(
              padding: EdgeInsets.zero,
              children: [
                ResponsiveBody(
                  child: Column(
                    children: [
                      for (final invoice in invoices) ...[
                        AppCard(
                          borderColor: AppColors.borderSubtle,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '#${invoice.invoiceNumber}',
                                    style: textTheme.titleMedium,
                                  ),
                                  StatusBadge(
                                    label: switch (invoice.status) {
                                      InvoiceStatus.paid => 'Paid',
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
                              const SizedBox(height: 4),
                              Text(
                                '${invoice.planName} · ${invoice.dateLabel}',
                                style: textTheme.bodySmall,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              const Divider(),
                              const SizedBox(height: AppSpacing.sm),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    invoice.amountLabel,
                                    style: textTheme.titleLarge,
                                  ),
                                  AppSecondaryButton(
                                    label: 'View Invoice',
                                    isFullWidth: false,
                                    onPressed: () => Navigator.of(context)
                                        .pushNamed(
                                      AppRoutes.invoiceDetails,
                                      arguments: invoice.invoiceNumber,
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

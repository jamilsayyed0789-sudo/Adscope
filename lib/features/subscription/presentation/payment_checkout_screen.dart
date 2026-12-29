import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../domain/subscription_models.dart';
import 'subscription_controller.dart';

/// UI-only payment checkout screen faithful to Stitch 8.6_payment_checkout.
class PaymentCheckoutScreen extends StatefulWidget {
  const PaymentCheckoutScreen({
    super.key,
    required this.controller,
  });

  final SubscriptionController controller;

  @override
  State<PaymentCheckoutScreen> createState() => _PaymentCheckoutScreenState();
}

class _PaymentCheckoutScreenState extends State<PaymentCheckoutScreen> {
  final _couponController = TextEditingController();
  String? _couponFeedback;

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  void _applyCoupon() {
    final ok = widget.controller.applyCoupon(_couponController.text);
    setState(() {
      _couponFeedback = ok
          ? 'Coupon SAVE50 applied (₹50.00 demo discount).'
          : 'Invalid coupon. Try SAVE50 for demo preview.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Payment Checkout'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: AppSpacing.md),
            child: Center(
              child: StatusBadge(
                label: 'UI Preview',
                variant: StatusBadgeVariant.secondary,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            final state = widget.controller.checkoutState;
            if (state == CheckoutResultState.processing) {
              return const AppLoadingIndicator(
                message: 'Preparing payment preview...',
              );
            }
            if (state == CheckoutResultState.successPreview) {
              return _ResultStateView(
                isSuccess: true,
                planName: widget.controller.checkoutPlan.name,
                totalLabel:
                    '₹${widget.controller.totalPayable.toStringAsFixed(2)}',
                onBackToForm: () => widget.controller
                    .setCheckoutPreviewState(CheckoutResultState.form),
                onDone: () => Navigator.of(context).pop(),
              );
            }
            if (state == CheckoutResultState.failurePreview) {
              return _ResultStateView(
                isSuccess: false,
                planName: widget.controller.checkoutPlan.name,
                totalLabel:
                    '₹${widget.controller.totalPayable.toStringAsFixed(2)}',
                onBackToForm: () => widget.controller
                    .setCheckoutPreviewState(CheckoutResultState.form),
                onDone: () => Navigator.of(context).pop(),
              );
            }

            final plan = widget.controller.checkoutPlan;

            return SingleChildScrollView(
              child: ResponsiveBody(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Order Summary
                    AppCard(
                      borderColor: AppColors.borderSubtle,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'SELECTED PLAN',
                                      style: textTheme.labelSmall?.copyWith(
                                        color: AppColors.secondary,
                                      ),
                                    ),
                                    Text(
                                      '${plan.name} Plan (Monthly)',
                                      style: textTheme.titleLarge,
                                    ),
                                    Text(
                                      '${plan.smsQuota} SMS credits • Automation suite',
                                      style: textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              TextButton(
                                onPressed: () => Navigator.of(context)
                                    .pushReplacementNamed(
                                        AppRoutes.planComparison),
                                child: const Text('Change'),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          const Divider(),
                          const SizedBox(height: AppSpacing.md),
                          _SummaryRow(
                            label: 'Plan Price (Provisional)',
                            value: '₹${plan.monthlyPriceInr}.00',
                          ),
                          if (widget.controller.discountAmount > 0) ...[
                            const SizedBox(height: 6),
                            _SummaryRow(
                              label: 'Coupon (SAVE50)',
                              value:
                                  '-₹${widget.controller.discountAmount.toStringAsFixed(2)}',
                              valueColor: AppColors.secondary,
                            ),
                          ],
                          const SizedBox(height: 6),
                          _SummaryRow(
                            label: 'GST (18% Demo)',
                            value:
                                '₹${widget.controller.gstAmount.toStringAsFixed(2)}',
                          ),
                          const SizedBox(height: AppSpacing.md),
                          const Divider(),
                          const SizedBox(height: AppSpacing.md),
                          _SummaryRow(
                            label: 'Total Payable',
                            value:
                                '₹${widget.controller.totalPayable.toStringAsFixed(2)}',
                            isBold: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Coupon
                    AppCard(
                      borderColor: AppColors.borderSubtle,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Have a Coupon Code?', style: textTheme.titleSmall),
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            children: [
                              Expanded(
                                child: AppTextField(
                                  controller: _couponController,
                                  hintText: 'Try SAVE50',
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              AppSecondaryButton(
                                label: 'Apply',
                                isFullWidth: false,
                                onPressed: _applyCoupon,
                              ),
                            ],
                          ),
                          if (_couponFeedback != null) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              _couponFeedback!,
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.secondary,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Payment Methods
                    Text('Select Payment Method', style: textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    _PaymentMethodTile(
                      title: 'UPI (GPay, PhonePe, Paytm)',
                      subtitle: 'Instant verification · Zero fee',
                      icon: Icons.qr_code_2_rounded,
                      selected: widget.controller.paymentMethod ==
                          PaymentMethodType.upi,
                      onTap: () => widget.controller
                          .setPaymentMethod(PaymentMethodType.upi),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _PaymentMethodTile(
                      title: 'Credit / Debit Card',
                      subtitle:
                          'Handled via hosted gateway (no card data stored locally)',
                      icon: Icons.credit_card_rounded,
                      selected: widget.controller.paymentMethod ==
                          PaymentMethodType.card,
                      onTap: () => widget.controller
                          .setPaymentMethod(PaymentMethodType.card),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _PaymentMethodTile(
                      title: 'Net Banking',
                      subtitle: 'HDFC, ICICI, SBI, Axis & more',
                      icon: Icons.account_balance_outlined,
                      selected: widget.controller.paymentMethod ==
                          PaymentMethodType.netBanking,
                      onTap: () => widget.controller
                          .setPaymentMethod(PaymentMethodType.netBanking),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    AppPrimaryButton(
                      label:
                          'Pay Now • ₹${widget.controller.totalPayable.toStringAsFixed(2)}',
                      icon: Icons.lock_outline_rounded,
                      onPressed: widget.controller.submitCheckoutPreview,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Center(
                      child: Text(
                        'UI prototype only — no real payment is processed.',
                        style: textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Preview Payment States
                    AppCard(
                      borderColor: AppColors.borderSubtle,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Preview Payment States',
                            style: textTheme.titleSmall,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            children: [
                              Expanded(
                                child: AppSecondaryButton(
                                  label: 'Success Preview',
                                  onPressed: () => widget.controller
                                      .setCheckoutPreviewState(
                                    CheckoutResultState.successPreview,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: AppSecondaryButton(
                                  label: 'Failure Preview',
                                  onPressed: () => widget.controller
                                      .setCheckoutPreviewState(
                                    CheckoutResultState.failurePreview,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.isBold = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isBold ? textTheme.titleMedium : textTheme.bodySmall,
        ),
        Text(
          value,
          style: (isBold ? textTheme.titleLarge : textTheme.labelLarge)
              ?.copyWith(color: valueColor ?? AppColors.textPrimary),
        ),
      ],
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  const _PaymentMethodTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      borderColor: selected ? AppColors.primary : AppColors.borderSubtle,
      backgroundColor:
          selected ? AppColors.primaryContainer.withValues(alpha: 0.5) : AppColors.surface,
      child: Row(
        children: [
          Icon(
            icon,
            color: selected ? AppColors.secondary : AppColors.textSecondary,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleSmall),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          Icon(
            selected
                ? Icons.radio_button_checked_rounded
                : Icons.radio_button_off_rounded,
            color: selected ? AppColors.primary : AppColors.textSecondary,
          ),
        ],
      ),
    );
  }
}

class _ResultStateView extends StatelessWidget {
  const _ResultStateView({
    required this.isSuccess,
    required this.planName,
    required this.totalLabel,
    required this.onBackToForm,
    required this.onDone,
  });

  final bool isSuccess;
  final String planName;
  final String totalLabel;
  final VoidCallback onBackToForm;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return ResponsiveBody(
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSuccess
                  ? Icons.check_circle_outline_rounded
                  : Icons.error_outline_rounded,
              color: isSuccess ? AppColors.success : AppColors.error,
              size: 56,
            ),
            const SizedBox(height: AppSpacing.md),
            StatusBadge(
              label: isSuccess
                  ? 'Payment Preview · Demo'
                  : 'Payment Failed Preview',
              variant: isSuccess
                  ? StatusBadgeVariant.success
                  : StatusBadgeVariant.error,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              isSuccess
                  ? 'Checkout Preview Completed'
                  : 'Payment Could Not Be Completed',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              isSuccess
                  ? 'UI preview for $planName Plan ($totalLabel). No real payment was charged; live gateway integration (e.g., Razorpay) is pending.'
                  : 'Demo failure state for $planName Plan ($totalLabel). Please retry or choose another payment method.',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            AppPrimaryButton(
              label: isSuccess ? 'Back to Subscription' : 'Retry Checkout',
              onPressed: isSuccess ? onDone : onBackToForm,
            ),
          ],
        ),
      ),
    );
  }
}

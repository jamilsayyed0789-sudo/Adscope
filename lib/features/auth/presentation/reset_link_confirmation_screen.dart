import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/utils/form_validators.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_spacing.dart';
import '../../../../widgets/widgets.dart';

/// Confirmation screen faithful to Stitch 1.5b_reset_link_sent.
class ResetLinkConfirmationScreen extends StatefulWidget {
  const ResetLinkConfirmationScreen({
    super.key,
    required this.email,
  });

  final String email;

  @override
  State<ResetLinkConfirmationScreen> createState() =>
      _ResetLinkConfirmationScreenState();
}

class _ResetLinkConfirmationScreenState
    extends State<ResetLinkConfirmationScreen> {
  bool _resent = false;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final masked = FormValidators.maskEmail(widget.email);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveBody(
            child: Column(
              children: [
                // Header matching Stitch 1.5b
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pushReplacementNamed(
                        AppRoutes.forgotPassword,
                      ),
                      tooltip: 'Back to Forgot Password',
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.surface,
                        side: const BorderSide(color: AppColors.borderSubtle),
                      ),
                      icon: const Icon(Icons.arrow_back_rounded, size: 20),
                    ),
                    Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusMd),
                          ),
                          child: const Icon(
                            Icons.bolt_rounded,
                            color: AppColors.textPrimary,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(AppConfig.appName, style: textTheme.titleMedium),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxl * 1.5),
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.successContainer,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.success.withValues(alpha: 0.35),
                    ),
                  ),
                  child: const Icon(
                    Icons.mark_email_read_outlined,
                    color: AppColors.onSuccessContainer,
                    size: 36,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                const StatusBadge(
                  label: 'Demo Mode · No Email Dispatched',
                  variant: StatusBadgeVariant.primary,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Reset Link Sent',
                  style: textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'When backend email delivery is connected, a password reset link will be sent to $masked.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                if (_resent) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.successContainer,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    ),
                    child: Text(
                      'Reset request queued again (demo mode).',
                      style: textTheme.labelMedium?.copyWith(
                        color: AppColors.onSuccessContainer,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.xxl * 1.5),
                AppPrimaryButton(
                  label: 'Return to Login',
                  onPressed: () {
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      AppRoutes.login,
                      (_) => false,
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                AppSecondaryButton(
                  label: 'Resend Reset Link',
                  onPressed: () => setState(() => _resent = true),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

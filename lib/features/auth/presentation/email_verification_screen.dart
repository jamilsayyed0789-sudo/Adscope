import 'package:flutter/material.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/services/supabase_service.dart';
import '../../../../core/utils/form_validators.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_spacing.dart';
import '../../../../widgets/widgets.dart';
import 'auth_controller.dart';

/// Pending email verification screen faithful to Stitch 1.6_email_verification.
class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({
    super.key,
    required this.authController,
    required this.initialEmail,
  });

  final AuthController authController;
  final String initialEmail;

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  late String _email;
  String? _statusNote;

  @override
  void initState() {
    super.initState();
    _email = widget.initialEmail;
  }

  Future<void> _resendEmail() async {
    final success =
        await widget.authController.resendVerificationEmail(_email);
    if (!mounted) return;
    setState(() {
      _statusNote = success
          ? (SupabaseService.isInitialized
              ? 'Verification email resent. Please check your inbox and spam folder.'
              : 'Verification request queued in demo mode (no real email dispatched).')
          : widget.authController.errorMessage;
    });
  }

  Future<void> _changeEmail() async {
    final controller = TextEditingController(text: _email);
    final formKey = GlobalKey<FormState>();

    final updated = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            'Change Email Address',
            style: Theme.of(dialogContext).textTheme.titleLarge,
          ),
          content: Form(
            key: formKey,
            child: AppTextField(
              controller: controller,
              label: 'Email Address',
              hintText: 'you@business.in',
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: FormValidators.validateEmail,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                Navigator.of(dialogContext).pop(controller.text.trim());
              },
              child: const Text('Update'),
            ),
          ],
        );
      },
    );

    controller.dispose();
    if (updated != null && mounted) {
      widget.authController.updatePendingVerificationEmail(updated);
      setState(() {
        _email = updated;
        _statusNote = 'Pending verification address updated.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final maskedEmail = FormValidators.maskEmail(_email);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.authController,
          builder: (context, _) {
            final isLoading = widget.authController.isLoading;

            return SingleChildScrollView(
              child: ResponsiveBody(
                child: Column(
                  children: [
                    // Header matching Stitch 1.6
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: isLoading
                              ? null
                              : () => Navigator.of(context).pushReplacementNamed(
                                    AppRoutes.register,
                                  ),
                          tooltip: 'Back to Registration',
                          style: IconButton.styleFrom(
                            backgroundColor: AppColors.surface,
                            side:
                                const BorderSide(color: AppColors.borderSubtle),
                          ),
                          icon:
                              const Icon(Icons.arrow_back_rounded, size: 20),
                        ),
                        const StatusBadge(
                          label: 'Step 2 of 2',
                          variant: StatusBadgeVariant.primary,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(maxHeight: 220),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusXl),
                        border: Border.all(color: AppColors.borderSubtle),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Image.asset(
                        'assets/images/email_verification_illustration.webp',
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox(
                          height: 180,
                          child: Center(
                            child: Icon(
                              Icons.mark_email_unread_outlined,
                              color: AppColors.warning,
                              size: 48,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    const StatusBadge(
                      label: 'Pending Verification',
                      variant: StatusBadgeVariant.warning,
                      icon: Icons.schedule_rounded,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Verify your email address',
                      style: textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Your account is registered for $maskedEmail. Once backend email delivery is connected, open the verification link sent to your inbox to activate your account.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (_statusNote != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        _statusNote!,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.secondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    AppPrimaryButton(
                      label: 'Continue to Login',
                      onPressed: isLoading
                          ? null
                          : () {
                              Navigator.of(context).pushNamedAndRemoveUntil(
                                AppRoutes.login,
                                (_) => false,
                              );
                            },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppSecondaryButton(
                      label: 'Resend Email',
                      isLoading: isLoading,
                      onPressed: _resendEmail,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextButton(
                      onPressed: isLoading ? null : _changeEmail,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.secondary,
                      ),
                      child: const Text('Change Email'),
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

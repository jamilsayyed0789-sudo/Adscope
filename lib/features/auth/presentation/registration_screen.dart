import 'package:flutter/material.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/utils/form_validators.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_spacing.dart';
import '../../../../widgets/widgets.dart';
import '../domain/auth_models.dart';
import 'auth_controller.dart';
import 'widgets/auth_brand_header.dart';

/// Account registration screen faithful to Stitch 1.4_registration_screen.
class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({
    super.key,
    required this.authController,
  });

  final AuthController authController;

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _businessNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _acceptedTerms = false;
  bool _hasSubmitted = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _businessNameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _hasSubmitted = true);
    widget.authController.clearError();

    final isFormValid = _formKey.currentState!.validate();
    if (!isFormValid || !_acceptedTerms) return;

    final success = await widget.authController.register(
      data: RegistrationData(
        fullName: _fullNameController.text.trim(),
        businessName: _businessNameController.text.trim(),
        email: _emailController.text.trim(),
        mobileNumber: _mobileController.text.trim(),
      ),
      password: _passwordController.text,
    );

    if (!mounted) return;
    if (success) {
      Navigator.of(context).pushReplacementNamed(
        AppRoutes.emailVerification,
        arguments: _emailController.text.trim(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.authController,
          builder: (context, _) {
            final isLoading = widget.authController.isLoading;
            final errorMessage = widget.authController.errorMessage;

            return SingleChildScrollView(
              child: ResponsiveBody(
                child: Form(
                  key: _formKey,
                  autovalidateMode: _hasSubmitted
                      ? AutovalidateMode.onUserInteraction
                      : AutovalidateMode.disabled,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header matching Stitch 1.4
                      Row(
                        children: [
                          IconButton(
                            onPressed: isLoading
                                ? null
                                : () => Navigator.of(context).pop(),
                            tooltip: 'Back',
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.surface,
                              side: const BorderSide(
                                color: AppColors.borderSubtle,
                              ),
                            ),
                            icon: const Icon(
                              Icons.arrow_back_rounded,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Create Account',
                                  style: textTheme.headlineSmall,
                                ),
                                Text(
                                  'Set up your business automation workspace',
                                  style: textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      if (errorMessage != null) ...[
                        AuthErrorBanner(
                          message: errorMessage,
                          onDismiss: widget.authController.clearError,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                      ],
                      AppTextField(
                        controller: _fullNameController,
                        label: 'Full Name',
                        hintText: 'Rajesh Sharma',
                        textInputAction: TextInputAction.next,
                        validator: FormValidators.validateFullName,
                      ),
                      const SizedBox(height: AppSpacing.md + 2),
                      AppTextField(
                        controller: _businessNameController,
                        label: 'Business Name',
                        hintText: 'Sharma Electronics',
                        textInputAction: TextInputAction.next,
                        validator: FormValidators.validateBusinessName,
                      ),
                      const SizedBox(height: AppSpacing.md + 2),
                      AppTextField(
                        controller: _emailController,
                        label: 'Email Address',
                        hintText: 'rajesh@sharmaelectronics.in',
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: FormValidators.validateEmail,
                      ),
                      const SizedBox(height: AppSpacing.md + 2),
                      Text('Mobile Number', style: textTheme.labelLarge),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 48,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md + 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusMd),
                              border: Border.all(color: AppColors.border),
                            ),
                            alignment: Alignment.center,
                            child: Text('+91', style: textTheme.titleSmall),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: AppTextField(
                              controller: _mobileController,
                              hintText: '98204 51230',
                              keyboardType: TextInputType.phone,
                              textInputAction: TextInputAction.next,
                              validator: FormValidators.validateMobileNumber,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md + 2),
                      AppPasswordField(
                        controller: _passwordController,
                        label: 'Password',
                        hintText: 'Minimum 8 characters',
                        textInputAction: TextInputAction.next,
                        validator: FormValidators.validatePassword,
                      ),
                      const SizedBox(height: AppSpacing.md + 2),
                      AppPasswordField(
                        controller: _confirmPasswordController,
                        label: 'Confirm Password',
                        hintText: 'Re-enter password',
                        textInputAction: TextInputAction.done,
                        validator: (value) =>
                            FormValidators.validateConfirmPassword(
                          value,
                          _passwordController.text,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 24,
                            height: 24,
                            child: Checkbox(
                              value: _acceptedTerms,
                              onChanged: isLoading
                                  ? null
                                  : (value) => setState(
                                        () => _acceptedTerms = value ?? false,
                                      ),
                              activeColor: AppColors.primary,
                              side: const BorderSide(color: AppColors.border),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                GestureDetector(
                                  onTap: isLoading
                                      ? null
                                      : () => setState(
                                            () => _acceptedTerms =
                                                !_acceptedTerms,
                                          ),
                                  child: Text(
                                    'I agree to the ',
                                    style: textTheme.bodySmall,
                                  ),
                                ),
                                InkWell(
                                  onTap: () => Navigator.of(context)
                                      .pushNamed(AppRoutes.legalSupport),
                                  child: Text(
                                    'Terms & Conditions',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: AppColors.secondary,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                                Text(' and ', style: textTheme.bodySmall),
                                InkWell(
                                  onTap: () => Navigator.of(context)
                                      .pushNamed(AppRoutes.legalSupport),
                                  child: Text(
                                    'Privacy Policy',
                                    style: textTheme.bodySmall?.copyWith(
                                      color: AppColors.secondary,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                                Text('.', style: textTheme.bodySmall),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (_hasSubmitted && !_acceptedTerms) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Please accept the Terms and Conditions to continue.',
                          style: textTheme.bodySmall
                              ?.copyWith(color: AppColors.error),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.xl),
                      AppPrimaryButton(
                        label: 'Create Account',
                        isLoading: isLoading,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Center(
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              'Already have an account? ',
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            TextButton(
                              onPressed: isLoading
                                  ? null
                                  : () => Navigator.of(context).pop(),
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.secondary,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 2,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text('Login'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

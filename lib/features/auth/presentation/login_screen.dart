import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/utils/form_validators.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_spacing.dart';
import '../../../../widgets/widgets.dart';
import 'auth_controller.dart';
import 'widgets/auth_brand_header.dart';

/// Email and password login screen faithful to Stitch 1.3_login_screen.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.authController,
  });

  final AuthController authController;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  final _passwordController = TextEditingController();
  bool _rememberMe = false;
  bool _hasSubmitted = false;

  @override
  void initState() {
    super.initState();
    final remembered = widget.authController.rememberedEmail;
    _emailController = TextEditingController(text: remembered ?? '');
    _rememberMe = remembered != null;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _hasSubmitted = true);
    widget.authController.clearError();
    if (!_formKey.currentState!.validate()) return;

    final success = await widget.authController.login(
      email: _emailController.text,
      password: _passwordController.text,
      rememberMe: _rememberMe,
    );

    if (!mounted) return;
    if (success) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.mainShell,
        (_) => false,
      );
    }
  }

  void _showGoogleComingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Google sign-in will be connected with backend auth.'),
      ),
    );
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
                      // Header matching Stitch 1.3
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius:
                                      BorderRadius.circular(AppSpacing.radiusMd),
                                  border: Border.all(
                                    color:
                                        AppColors.textPrimary.withValues(alpha: 0.15),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.bolt_rounded,
                                  color: AppColors.textPrimary,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm + 2),
                              Text(
                                AppConfig.appName,
                                style: textTheme.titleLarge,
                              ),
                            ],
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(context)
                                .pushNamed(AppRoutes.phoneOtpLogin),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.secondary,
                            ),
                            child: const Text('Login with OTP'),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Text('Welcome Back', style: textTheme.headlineMedium),
                      const SizedBox(height: AppSpacing.xs + 2),
                      Text(
                        'Manage your business communication smarter.',
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      if (errorMessage != null) ...[
                        AuthErrorBanner(
                          message: errorMessage,
                          onDismiss: widget.authController.clearError,
                        ),
                        if (widget.authController.requiresEmailVerification) ...[
                          const SizedBox(height: AppSpacing.xs),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () => Navigator.of(context).pushNamed(
                                AppRoutes.emailVerification,
                                arguments: widget.authController
                                        .pendingVerificationEmail ??
                                    _emailController.text.trim(),
                              ),
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.secondary,
                              ),
                              child: const Text('Go to Email Verification'),
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.lg),
                      ],
                      AppTextField(
                        controller: _emailController,
                        label: 'Email address',
                        hintText: 'you@business.in',
                        prefixIcon: Icons.mail_outline_rounded,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        validator: FormValidators.validateEmail,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppPasswordField(
                        controller: _passwordController,
                        textInputAction: TextInputAction.done,
                        validator: (value) => FormValidators.validateRequired(
                          value,
                          fieldName: 'Password',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          SizedBox(
                            width: 24,
                            height: 24,
                            child: Checkbox(
                              value: _rememberMe,
                              onChanged: isLoading
                                  ? null
                                  : (value) => setState(
                                        () => _rememberMe = value ?? false,
                                      ),
                              activeColor: AppColors.primary,
                              side: const BorderSide(color: AppColors.border),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          GestureDetector(
                            onTap: isLoading
                                ? null
                                : () => setState(
                                      () => _rememberMe = !_rememberMe,
                                    ),
                            child: Text(
                              'Remember me',
                              style: textTheme.bodySmall,
                            ),
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: isLoading
                                ? null
                                : () {
                                    widget.authController.clearError();
                                    Navigator.of(context).pushNamed(
                                      AppRoutes.forgotPassword,
                                    );
                                  },
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.secondary,
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text('Forgot Password?'),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      AppPrimaryButton(
                        label: 'Login',
                        isLoading: isLoading,
                        onPressed: _submit,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Row(
                        children: [
                          const Expanded(child: Divider()),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                            ),
                            child: Text('OR', style: textTheme.labelSmall),
                          ),
                          const Expanded(child: Divider()),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppSecondaryButton(
                        label: 'Continue with Google',
                        icon: Icons.account_circle_outlined,
                        onPressed: isLoading ? null : _showGoogleComingSoon,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Center(
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              "Don't have an account? ",
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            TextButton(
                              onPressed: isLoading
                                  ? null
                                  : () {
                                      widget.authController.clearError();
                                      Navigator.of(context)
                                          .pushNamed(AppRoutes.register);
                                    },
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.secondary,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 2,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text('Create Account'),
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

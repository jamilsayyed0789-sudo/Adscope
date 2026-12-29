import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/utils/form_validators.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../../auth/presentation/auth_controller.dart';
import 'profile_controller.dart';

/// Account & Security screen faithful to Stitch 9.4_account_security.
class AccountSecurityScreen extends StatefulWidget {
  const AccountSecurityScreen({
    super.key,
    required this.controller,
    this.authController,
  });

  final ProfileController controller;
  final AuthController? authController;

  @override
  State<AccountSecurityScreen> createState() => _AccountSecurityScreenState();
}

class _AccountSecurityScreenState extends State<AccountSecurityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _isUpdatingPassword = false;
  bool _isResendingVerification = false;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _updatePassword() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = widget.authController;
    if (auth == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Auth session controller is unavailable in this view.'),
        ),
      );
      return;
    }

    setState(() => _isUpdatingPassword = true);
    final success = await auth.updatePassword(_newController.text);
    if (!mounted) return;
    setState(() => _isUpdatingPassword = false);

    if (success) {
      _currentController.clear();
      _newController.clear();
      _confirmController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password updated successfully.')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            auth.errorMessage ?? 'Unable to update password right now.',
          ),
        ),
      );
    }
  }

  Future<void> _resendVerification(String email) async {
    final auth = widget.authController;
    if (auth == null || email.trim().isEmpty) return;
    setState(() => _isResendingVerification = true);
    final ok = await auth.resendVerificationEmail(email);
    if (!mounted) return;
    setState(() => _isResendingVerification = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Verification email sent to $email.'
              : (auth.errorMessage ?? 'Unable to resend verification email.'),
        ),
      ),
    );
  }

  Future<void> _logout() async {
    final confirmed = await showAppConfirmationDialog(
      context,
      title: 'Log Out',
      message: 'Sign out of your active Adsscope session on this device?',
      confirmLabel: 'Log Out',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;
    await widget.authController?.logout();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.login,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.controller.profile;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Account & Security')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Email & Mobile Number',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        profile?.email ?? '—',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        profile?.mobileNumber ?? '—',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          StatusBadge(
                            label: (profile?.isVerified ?? false)
                                ? 'Email Verified'
                                : 'Pending Verification',
                            variant: (profile?.isVerified ?? false)
                                ? StatusBadgeVariant.success
                                : StatusBadgeVariant.warning,
                          ),
                          const Spacer(),
                          if (!(profile?.isVerified ?? false) &&
                              widget.authController != null &&
                              (profile?.email.isNotEmpty ?? false))
                            TextButton(
                              onPressed: _isResendingVerification
                                  ? null
                                  : () => _resendVerification(profile!.email),
                              child: Text(
                                _isResendingVerification
                                    ? 'Sending...'
                                    : 'Resend Verification',
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Active Session',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        widget.authController?.isAuthenticated == true
                            ? 'Signed in as ${widget.authController?.currentUser?.email ?? profile?.email ?? 'authenticated user'}'
                            : 'No active remote session detected.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppCard(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Change Password',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppPasswordField(
                          controller: _currentController,
                          label: 'Current Password',
                          validator: (v) => FormValidators.validateRequired(
                            v,
                            fieldName: 'Current password',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppPasswordField(
                          controller: _newController,
                          label: 'New Password',
                          validator: FormValidators.validatePassword,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        AppPasswordField(
                          controller: _confirmController,
                          label: 'Confirm New Password',
                          validator: (v) =>
                              FormValidators.validateConfirmPassword(
                            v,
                            _newController.text,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        AppPrimaryButton(
                          label: 'Update Password',
                          isLoading: _isUpdatingPassword,
                          onPressed: _updatePassword,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () => Navigator.of(context)
                                .pushNamed(AppRoutes.forgotPassword),
                            child: const Text('Forgot Password?'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppSecondaryButton(
                  label: 'Notification Settings',
                  icon: Icons.notifications_outlined,
                  onPressed: () => Navigator.of(context)
                      .pushNamed(AppRoutes.notificationSettings),
                ),
                if (widget.authController != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  AppSecondaryButton(
                    label: 'Secure Logout',
                    icon: Icons.logout_rounded,
                    isDestructive: true,
                    onPressed: _logout,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

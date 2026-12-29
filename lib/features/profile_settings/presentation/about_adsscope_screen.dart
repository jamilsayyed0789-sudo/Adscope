import 'package:flutter/material.dart';

import '../../../core/config/app_config.dart';
import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';

/// About Adsscope screen faithful to Stitch 9.8_about_adsscope.
class AboutAdsscopeScreen extends StatelessWidget {
  const AboutAdsscopeScreen({
    super.key,
    required this.onLogoutRequested,
  });

  final VoidCallback onLogoutRequested;

  Future<void> _confirmDeleteAccount(BuildContext context) async {
    final confirmed = await showAppConfirmationDialog(
      context,
      title: 'Delete Account?',
      message:
          'This is a UI-only preview. No real account will be deleted until backend integration is connected.',
      confirmLabel: 'Confirm Demo',
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Account deletion is disabled in local demo mode.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('About Adsscope')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveBody(
            child: Column(
              children: [
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.primary, AppColors.secondary],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius:
                              BorderRadius.circular(AppSpacing.radiusLg),
                        ),
                        child: const Icon(
                          Icons.bolt_rounded,
                          color: AppColors.textPrimary,
                          size: 34,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(AppConfig.appName, style: textTheme.headlineSmall),
                      Text(
                        'Version 1.0.0+1 · ${AppConfig.appTagline}',
                        style: textTheme.bodySmall,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Adsscope helps businesses automate SMS, official WhatsApp Business Platform replies, and Android call follow-ups.',
                        style: textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppCard(
                  padding: EdgeInsets.zero,
                  borderColor: AppColors.borderSubtle,
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.privacy_tip_outlined),
                        title: const Text('Privacy Policy & Terms'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.of(context)
                            .pushNamed(AppRoutes.legalSupport),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.description_outlined),
                        title: const Text('Open-Source Licenses'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => showLicensePage(
                          context: context,
                          applicationName: AppConfig.appName,
                          applicationVersion: '1.0.0+1',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                AppSecondaryButton(
                  label: 'Logout',
                  icon: Icons.logout_rounded,
                  isDestructive: true,
                  onPressed: () async {
                    final confirmed = await showAppConfirmationDialog(
                      context,
                      title: 'Log Out',
                      message: 'Are you sure you want to log out of Adsscope?',
                      confirmLabel: 'Logout',
                      isDestructive: true,
                    );
                    if (confirmed) {
                      onLogoutRequested();
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                TextButton(
                  onPressed: () => _confirmDeleteAccount(context),
                  style: TextButton.styleFrom(foregroundColor: AppColors.error),
                  child: const Text('Delete Account'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

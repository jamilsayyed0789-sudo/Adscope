import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import 'profile_controller.dart';

/// Privacy Settings screen covering policies, data usage, account data, and
/// account deletion request entry point.
class PrivacySettingsScreen extends StatelessWidget {
  const PrivacySettingsScreen({
    super.key,
    required this.controller,
  });

  final ProfileController controller;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final profile = controller.profile;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Privacy Settings')),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            ResponsiveBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Data Usage Information', style: textTheme.titleMedium),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Adsscope uses your business profile, automation rules, and authorized channel logs solely to execute your configured SMS, WhatsApp, and Call workflows.',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Account Data Information', style: textTheme.titleMedium),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'Stored records include your account identity (${profile?.email ?? 'authenticated user'}), business settings, automation rules, activity logs, and active push device tokens protected by Row Level Security.',
                          style: textTheme.bodySmall,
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
                          title: const Text('Privacy Policy'),
                          subtitle: const Text('How Adsscope handles business & customer data'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => Navigator.of(context)
                              .pushNamed(AppRoutes.legalSupport),
                        ),
                        const Divider(),
                        ListTile(
                          leading: const Icon(Icons.gavel_outlined),
                          title: const Text('Terms and Conditions'),
                          subtitle: const Text('Platform, telecom & Meta compliance terms'),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => Navigator.of(context)
                              .pushNamed(AppRoutes.legalSupport),
                        ),
                        const Divider(),
                        ListTile(
                          leading: const Icon(
                            Icons.delete_forever_outlined,
                            color: AppColors.error,
                          ),
                          title: const Text(
                            'Request Account Deletion',
                            style: TextStyle(color: AppColors.error),
                          ),
                          subtitle: const Text(
                            'Review data impact and submit a backend deletion request',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => Navigator.of(context)
                              .pushNamed(AppRoutes.accountDeletion),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import 'profile_controller.dart';

/// Profile & Settings tab faithful to Stitch 9.1_profile_settings.
class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({
    super.key,
    required this.controller,
    required this.onSelectTab,
    required this.onLogoutRequested,
  });

  final ProfileController controller;
  final ValueChanged<int> onSelectTab;
  final VoidCallback onLogoutRequested;

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.controller.isLoading && widget.controller.profile == null) {
      widget.controller.load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        if (widget.controller.isLoading || widget.controller.profile == null) {
          return const AppLoadingIndicator(message: 'Loading profile...');
        }

        final profile = widget.controller.profile!;

        return ListView(
          padding: EdgeInsets.zero,
          children: [
            ResponsiveBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // User Profile Card
                  AppCard(
                    borderColor: AppColors.borderSubtle,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color:
                                      AppColors.primary.withValues(alpha: 0.5),
                                  width: 2,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Image.asset(
                                'assets/images/profile_avatar.webp',
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => const Center(
                                  child: Icon(Icons.person_outline_rounded),
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          profile.fullName,
                                          style: textTheme.titleLarge,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      StatusBadge(
                                        label: profile.accountStatus,
                                        variant: StatusBadgeVariant.success,
                                      ),
                                    ],
                                  ),
                                  Text(
                                    profile.businessName,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: AppColors.secondary,
                                    ),
                                  ),
                                  Text(
                                    profile.email,
                                    style: textTheme.bodySmall,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    profile.mobileNumber,
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        const Divider(),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Account created: ${profile.accountCreatedLabel}',
                              style: textTheme.bodySmall,
                            ),
                            Text(
                              profile.isVerified ? 'Verified' : 'Unverified',
                              style: textTheme.labelMedium?.copyWith(
                                color: AppColors.secondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Row(
                          children: [
                            Expanded(
                              child: AppPrimaryButton(
                                label: 'Edit Profile',
                                icon: Icons.edit_outlined,
                                onPressed: () => Navigator.of(context)
                                    .pushNamed(AppRoutes.editProfile),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm + 2),
                            Expanded(
                              child: AppSecondaryButton(
                                label: 'Change Password',
                                icon: Icons.lock_reset_rounded,
                                onPressed: () => Navigator.of(context)
                                    .pushNamed(AppRoutes.accountSecurity),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),

                  // Subscription Summary Banner
                  AppCard(
                    onTap: () => widget.onSelectTab(3),
                    backgroundColor: AppColors.primaryContainer,
                    borderColor: AppColors.primary.withValues(alpha: 0.4),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.2),
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusMd),
                          ),
                          child: const Icon(
                            Icons.workspace_premium_outlined,
                            color: AppColors.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Standard Plan · ₹499/mo',
                                style: textTheme.titleSmall?.copyWith(
                                  color: AppColors.onPrimaryContainer,
                                ),
                              ),
                              Text(
                                '180 / 500 SMS used · Renews 01 Jan 2027',
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.onPrimaryContainer
                                      .withValues(alpha: 0.8),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.onPrimaryContainer,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  Text('Business & Preferences', style: textTheme.labelLarge),
                  const SizedBox(height: AppSpacing.sm),
                  AppCard(
                    padding: EdgeInsets.zero,
                    borderColor: AppColors.borderSubtle,
                    child: Column(
                      children: [
                        _SettingsTile(
                          icon: Icons.storefront_outlined,
                          iconColor: AppColors.primary,
                          title: 'Business Settings',
                          subtitle: 'Logo, hours, IST timezone & signature',
                          onTap: () => Navigator.of(context)
                              .pushNamed(AppRoutes.businessInfo),
                        ),
                        const Divider(),
                        _SettingsTile(
                          icon: Icons.notifications_active_outlined,
                          iconColor: AppColors.secondary,
                          title: 'Notification Settings',
                          subtitle: 'SMS, WhatsApp, calls & billing alerts',
                          onTap: () => Navigator.of(context)
                              .pushNamed(AppRoutes.notificationSettings),
                        ),
                        const Divider(),
                        _SettingsTile(
                          icon: Icons.security_outlined,
                          iconColor: AppColors.secondary,
                          title: 'Account & Security',
                          subtitle: 'Password, verification, session & logout',
                          onTap: () => Navigator.of(context)
                              .pushNamed(AppRoutes.accountSecurity),
                        ),
                        const Divider(),
                        _SettingsTile(
                          icon: Icons.tune_rounded,
                          iconColor: AppColors.primary,
                          title: 'App Preferences',
                          subtitle: 'Language, theme, version & cache',
                          onTap: () => Navigator.of(context)
                              .pushNamed(AppRoutes.appPreferences),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  Text('Device & Permissions', style: textTheme.labelLarge),
                  const SizedBox(height: AppSpacing.sm),
                  AppCard(
                    padding: EdgeInsets.zero,
                    borderColor: AppColors.borderSubtle,
                    child: Column(
                      children: [
                        _SettingsTile(
                          icon: Icons.android_rounded,
                          iconColor: AppColors.warning,
                          title: 'Permissions & Device Status',
                          subtitle:
                              'SMS, Phone, Contacts & Battery optimization',
                          onTap: () => Navigator.of(context)
                              .pushNamed(AppRoutes.androidPermissions),
                        ),
                        const Divider(),
                        _SettingsTile(
                          icon: Icons.checklist_rounded,
                          iconColor: AppColors.secondary,
                          title: 'Setup Checklist & Onboarding',
                          subtitle: 'Revisit first-time setup steps',
                          onTap: () => Navigator.of(context)
                              .pushNamed(AppRoutes.firstTimeDashboard),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  Text('Support & Legal', style: textTheme.labelLarge),
                  const SizedBox(height: AppSpacing.sm),
                  AppCard(
                    padding: EdgeInsets.zero,
                    borderColor: AppColors.borderSubtle,
                    child: Column(
                      children: [
                        _SettingsTile(
                          icon: Icons.help_outline_rounded,
                          iconColor: AppColors.secondary,
                          title: 'Help & Support',
                          subtitle: 'Guides, FAQs & support tickets',
                          onTap: () => Navigator.of(context)
                              .pushNamed(AppRoutes.helpSupport),
                        ),
                        const Divider(),
                        _SettingsTile(
                          icon: Icons.privacy_tip_outlined,
                          iconColor: AppColors.textSecondary,
                          title: 'Privacy & Account Deletion',
                          subtitle: 'Data usage, legal policies & deletion request',
                          onTap: () => Navigator.of(context)
                              .pushNamed(AppRoutes.privacySettings),
                        ),
                        const Divider(),
                        _SettingsTile(
                          icon: Icons.info_outline_rounded,
                          iconColor: AppColors.primary,
                          title: 'About Adsscope',
                          subtitle: 'Version, licenses & account actions',
                          onTap: () => Navigator.of(context)
                              .pushNamed(AppRoutes.aboutAdsscope),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppSecondaryButton(
                    label: 'Logout',
                    icon: Icons.logout_rounded,
                    onPressed: widget.onLogoutRequested,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: iconColor),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.textSecondary,
      ),
    );
  }
}

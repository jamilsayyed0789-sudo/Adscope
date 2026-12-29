import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import 'onboarding_controller.dart';
import 'widgets/onboarding_step_header.dart';

/// Step 3 of setup wizard: explain Android runtime permissions (Stitch 10.6).
class PermissionsIntroScreen extends StatelessWidget {
  const PermissionsIntroScreen({
    super.key,
    required this.controller,
  });

  final OnboardingController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Device Permissions')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            return SingleChildScrollView(
              child: ResponsiveBody(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const OnboardingStepHeader(
                      currentStep: 3,
                      totalSteps: 5,
                      title: "Let's Configure Your Device",
                      subtitle:
                          'Permissions are not granted automatically. Adsscope requests Android access only when you enable a channel.',
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    _PermissionTile(
                      icon: Icons.sms_outlined,
                      title: 'SMS Access',
                      subtitle:
                          'Detects incoming SMS triggers when device-based SMS rules are enabled.',
                      granted: controller.smsPermissionReady,
                      onToggle: () => controller.setPermissionStatus(
                        sms: !controller.smsPermissionReady,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _PermissionTile(
                      icon: Icons.phone_in_talk_outlined,
                      title: 'Phone & Call-State Access',
                      subtitle:
                          'Detects incoming, missed, and ended calls for automated follow-ups.',
                      granted: controller.callPermissionReady,
                      onToggle: () => controller.setPermissionStatus(
                        call: !controller.callPermissionReady,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _PermissionTile(
                      icon: Icons.notifications_outlined,
                      title: 'Notification Access',
                      subtitle:
                          'Displays automation alerts, delivery confirmations, and quota warnings.',
                      granted: controller.notificationsReady,
                      onToggle: () => controller.setPermissionStatus(
                        notifications: !controller.notificationsReady,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _PermissionTile(
                      icon: Icons.contacts_outlined,
                      title: 'Contacts Access (Optional)',
                      subtitle:
                          'Optional permission used only for saved-contact vs. unknown-number rules.',
                      granted: controller.contactsPermissionReady,
                      onToggle: () => controller.setPermissionStatus(
                        contacts: !controller.contactsPermissionReady,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _PermissionTile(
                      icon: Icons.battery_saver_outlined,
                      title: 'Background Activity Guidance',
                      subtitle:
                          'Exempt Adsscope from OEM battery optimization where supported.',
                      granted: controller.backgroundGuidanceReviewed,
                      actionLabelGranted: 'Reviewed',
                      actionLabelPending: 'Mark Reviewed',
                      onToggle: () => controller.setPermissionStatus(
                        backgroundGuidance:
                            !controller.backgroundGuidanceReviewed,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AppPrimaryButton(
                      label: 'Continue Setup',
                      icon: Icons.arrow_forward_rounded,
                      onPressed: () {
                        Navigator.of(context)
                            .pushNamed(AppRoutes.onboardingWhatsappSetup);
                      },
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

class _PermissionTile extends StatelessWidget {
  const _PermissionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.granted,
    required this.onToggle,
    this.actionLabelGranted = 'Reset Status',
    this.actionLabelPending = 'Mark Checked (Demo)',
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool granted;
  final VoidCallback onToggle;
  final String actionLabelGranted;
  final String actionLabelPending;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.secondary, size: 22),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    StatusBadge(
                      label: granted ? 'Checked (Demo)' : 'Not Granted',
                      variant: granted
                          ? StatusBadgeVariant.secondary
                          : StatusBadgeVariant.warning,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: AppSpacing.sm),
                TextButton(
                  onPressed: onToggle,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.secondary,
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(granted ? actionLabelGranted : actionLabelPending),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

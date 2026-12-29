import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../data/android_sms_service.dart';
import '../domain/sms_models.dart';
import 'sms_controller.dart';

/// Android SMS permissions and platform restriction notice (Stitch 3.5).
class SmsPermissionsScreen extends StatelessWidget {
  const SmsPermissionsScreen({
    super.key,
    required this.controller,
  });

  final SmsController controller;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('SMS Permissions'),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.androidPermissions),
            style: TextButton.styleFrom(foregroundColor: AppColors.secondary),
            child: const Text('Instructions'),
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final perms = controller.permissions;

            return SingleChildScrollView(
              child: ResponsiveBody(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppCard(
                      borderColor: AppColors.borderSubtle,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.verified_user_outlined,
                            color: AppColors.secondary,
                            size: 20,
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  controller.restrictionNotice,
                                  style: textTheme.bodySmall,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                StatusBadge(
                                  label: controller.isDefaultSmsApp
                                      ? 'Default SMS App'
                                      : 'Not Default SMS Handler',
                                  variant: StatusBadgeVariant.neutral,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _PermissionCard(
                      title: 'Receive SMS',
                      description:
                          'Detects incoming customer SMS messages so your active rules can trigger.',
                      state: perms[SmsPermissionType.receiveSms] ??
                          AndroidPermissionState.notGranted,
                      onRequest: () =>
                          controller.requestPermission(SmsPermissionType.receiveSms),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _PermissionCard(
                      title: 'Send SMS',
                      description:
                          'Allows Adsscope to dispatch configured auto-reply messages when permitted.',
                      state: perms[SmsPermissionType.sendSms] ??
                          AndroidPermissionState.notGranted,
                      onRequest: () =>
                          controller.requestPermission(SmsPermissionType.sendSms),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _PermissionCard(
                      title: 'Read SMS (Only if Required)',
                      description:
                          'Used only for keyword-matching automations when checking message content.',
                      state: perms[SmsPermissionType.readSms] ??
                          AndroidPermissionState.notGranted,
                      onRequest: () =>
                          controller.requestPermission(SmsPermissionType.readSms),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _PermissionCard(
                      title: 'Phone State (Dual-SIM Detection)',
                      description:
                          'Detects installed SIM cards and operator names so you can choose SIM 1 or SIM 2.',
                      state: perms[SmsPermissionType.readPhoneState] ??
                          AndroidPermissionState.notGranted,
                      onRequest: () => controller.requestPermission(
                        SmsPermissionType.readPhoneState,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _PermissionCard(
                      title: 'Background Execution (Where Supported)',
                      description:
                          'Helps keep SMS triggers responsive when the screen is off, subject to OEM limits.',
                      state: perms[SmsPermissionType.backgroundExecution] ??
                          AndroidPermissionState.notGranted,
                      onRequest: () => controller.requestPermission(
                        SmsPermissionType.backgroundExecution,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppSecondaryButton(
                      label: 'Open Android App Settings',
                      icon: Icons.settings_outlined,
                      onPressed: controller.openAppSettings,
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

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.title,
    required this.description,
    required this.state,
    required this.onRequest,
  });

  final String title;
  final String description;
  final AndroidPermissionState state;
  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context) {
    final isGranted = state == AndroidPermissionState.granted;

    return AppCard(
      borderColor: AppColors.borderSubtle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              StatusBadge(
                label: isGranted ? 'Granted' : 'Not Granted',
                variant: isGranted
                    ? StatusBadgeVariant.success
                    : StatusBadgeVariant.warning,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          isGranted
              ? AppSecondaryButton(
                  label: 'Granted in Android',
                  onPressed: onRequest,
                )
              : AppPrimaryButton(
                  label: 'Grant Permission',
                  onPressed: onRequest,
                ),
        ],
      ),
    );
  }
}

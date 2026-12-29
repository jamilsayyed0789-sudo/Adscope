import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../domain/call_models.dart';
import 'call_controller.dart';

/// Android Call permissions & platform restrictions screen (Stitch 5.5).
class CallPermissionsScreen extends StatelessWidget {
  const CallPermissionsScreen({
    super.key,
    required this.controller,
  });

  final CallController controller;

  static const _items = [
    (
      CallPermissionType.phoneState,
      'Phone State Access',
      'Required',
      'Detects incoming, ringing, and ended call states via Telephony/PhoneState.',
    ),
    (
      CallPermissionType.callLog,
      'Call Log Access',
      'Optional · If required',
      'Used on Android 9+ if caller number resolution or missed-call verification is needed.',
    ),
    (
      CallPermissionType.smsSending,
      'SMS Sending Permission',
      'Required for SMS Reply',
      'Allows dispatching automated SMS replies when permitted by Play policy.',
    ),
    (
      CallPermissionType.contacts,
      'Contacts Access',
      'Optional',
      'Required only if you enable saved-contacts or unknown-number filters.',
    ),
    (
      CallPermissionType.notifications,
      'Notifications',
      'Optional',
      'Displays foreground listener status and delivery/failure alerts.',
    ),
    (
      CallPermissionType.backgroundExecution,
      'Background Execution Settings',
      'Required',
      'Exempt Adsscope from OEM battery optimization where supported.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Android Permissions')),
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
                      borderColor: AppColors.secondary.withValues(alpha: 0.4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.shield_outlined,
                                color: AppColors.secondary,
                                size: 20,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  'Android Platform Notice',
                                  style: textTheme.titleSmall,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              StatusBadge(
                                label: controller.isDefaultDialer
                                    ? 'Default Dialer'
                                    : 'Standard App',
                                variant: StatusBadgeVariant.neutral,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          for (final note in controller.platformLimitations) ...[
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text('• $note', style: textTheme.bodySmall),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    for (final (type, title, req, desc) in _items) ...[
                      _CallPermissionCard(
                        title: title,
                        requirementLabel: req,
                        description: desc,
                        granted: perms[type] ?? false,
                        onTap: () => controller.requestPermission(type),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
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

class _CallPermissionCard extends StatelessWidget {
  const _CallPermissionCard({
    required this.title,
    required this.requirementLabel,
    required this.description,
    required this.granted,
    required this.onTap,
  });

  final String title;
  final String requirementLabel;
  final String description;
  final bool granted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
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
                    Text(
                      requirementLabel,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppColors.secondary,
                          ),
                    ),
                  ],
                ),
              ),
              StatusBadge(
                label: granted ? 'Granted' : 'Not granted',
                variant: granted
                    ? StatusBadgeVariant.success
                    : StatusBadgeVariant.warning,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(description, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: AppSpacing.md),
          granted
              ? AppSecondaryButton(
                  label: 'Granted in Android',
                  onPressed: onTap,
                )
              : AppPrimaryButton(
                  label: 'Grant Permission',
                  onPressed: onTap,
                ),
        ],
      ),
    );
  }
}

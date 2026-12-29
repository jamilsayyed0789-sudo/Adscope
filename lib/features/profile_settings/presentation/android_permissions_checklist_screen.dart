import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../domain/profile_models.dart';
import 'profile_controller.dart';

/// Permissions & Device Status screen faithful to Stitch 9.3.
class AndroidPermissionsChecklistScreen extends StatelessWidget {
  const AndroidPermissionsChecklistScreen({
    super.key,
    required this.controller,
  });

  final ProfileController controller;

  static const _items = [
    (
      DevicePermissionKind.sms,
      'SMS Permission',
      'Allows detecting incoming SMS triggers and sending device-based SMS replies where permitted.',
    ),
    (
      DevicePermissionKind.phoneCallState,
      'Phone / Call-State Permission',
      'Required to detect incoming, missed, and ended calls on Android.',
    ),
    (
      DevicePermissionKind.contacts,
      'Contacts Permission',
      'Used optionally for saved-contact vs. unknown-number automation rules.',
    ),
    (
      DevicePermissionKind.notifications,
      'Notifications Permission',
      'Allows Adsscope to display automation alerts and foreground status.',
    ),
    (
      DevicePermissionKind.backgroundActivity,
      'Background Activity Guidance',
      'Disable aggressive OEM battery optimization so event receivers remain responsive.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Permissions & Device Status')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final perms = controller.permissions;

            return ListView(
              padding: EdgeInsets.zero,
              children: [
                ResponsiveBody(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppCard(
                        borderColor: AppColors.secondary.withValues(alpha: 0.4),
                        child: Text(
                          'Permissions start as Not Granted until verified on an Android device. Native permission_handler / MethodChannel checks will be wired in the Android integration phase.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      for (final (kind, title, purpose) in _items) ...[
                        Builder(
                          builder: (context) {
                            final granted = perms[kind] ?? false;
                            return AppCard(
                              borderColor: AppColors.borderSubtle,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          title,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium,
                                        ),
                                      ),
                                      StatusBadge(
                                        label: granted
                                            ? 'Granted (Demo)'
                                            : 'Not Granted',
                                        variant: granted
                                            ? StatusBadgeVariant.success
                                            : StatusBadgeVariant.warning,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    purpose,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  AppSecondaryButton(
                                    label: kind ==
                                            DevicePermissionKind
                                                .backgroundActivity
                                        ? 'Open Settings Guide (Demo)'
                                        : (granted
                                            ? 'Reset Demo Status'
                                            : 'Configure / Check'),
                                    onPressed: () =>
                                        controller.togglePermission(kind),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import 'onboarding_controller.dart';

/// First-time setup checklist dashboard faithful to Stitch 10.10.
class FirstTimeDashboardScreen extends StatelessWidget {
  const FirstTimeDashboardScreen({
    super.key,
    required this.controller,
  });

  final OnboardingController controller;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Setup Checklist')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final completed = controller.completedChecklistCount;
            final percent = (controller.checklistProgress * 100).round();

            return ListView(
              padding: EdgeInsets.zero,
              children: [
                ResponsiveBody(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppCard(
                        backgroundColor: AppColors.primaryContainer,
                        borderColor: AppColors.primary.withValues(alpha: 0.45),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'FIRST-TIME SETUP',
                                      style: textTheme.labelSmall?.copyWith(
                                        color: AppColors.secondary,
                                      ),
                                    ),
                                    Text(
                                      '$completed of 5 completed',
                                      style: textTheme.titleLarge?.copyWith(
                                        color: AppColors.onPrimaryContainer,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  '$percent%',
                                  style: textTheme.titleLarge?.copyWith(
                                    color: AppColors.onPrimaryContainer,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusFull),
                              child: LinearProgressIndicator(
                                value: controller.checklistProgress,
                                minHeight: 8,
                                backgroundColor: AppColors.surface,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.secondary,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              'Finish the remaining steps below or continue setup later from Profile & Settings.',
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.onPrimaryContainer
                                    .withValues(alpha: 0.85),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      const SectionHeading(title: 'Setup Checklist'),
                      const SizedBox(height: AppSpacing.md),
                      AppCard(
                        padding: EdgeInsets.zero,
                        borderColor: AppColors.borderSubtle,
                        child: Column(
                          children: [
                            _ChecklistTile(
                              title: 'Complete business profile',
                              subtitle: controller.businessProfileCompleted
                                  ? '${controller.businessProfile.businessName} saved'
                                  : 'Add business name, email & phone',
                              isDone: controller.businessProfileCompleted,
                              onTap: () => Navigator.of(context)
                                  .pushNamed(AppRoutes.onboardingBusinessSetup),
                            ),
                            const Divider(),
                            _ChecklistTile(
                              title: 'Configure SMS',
                              subtitle: controller.smsConfigured
                                  ? 'Default reply template ready'
                                  : 'Set default SMS auto-reply',
                              isDone: controller.smsConfigured,
                              onTap: () => Navigator.of(context)
                                  .pushNamed(AppRoutes.onboardingSmsConfig),
                            ),
                            const Divider(),
                            _ChecklistTile(
                              title: 'Connect WhatsApp',
                              subtitle: switch (controller.whatsappState) {
                                OnboardingWhatsappState.notConnected =>
                                  'Link official Meta Business account',
                                OnboardingWhatsappState.pending =>
                                  'Pending Meta OAuth verification',
                                OnboardingWhatsappState.error =>
                                  'Connection error — retry setup',
                              },
                              isDone: false,
                              isPending: controller.whatsappState ==
                                  OnboardingWhatsappState.pending,
                              onTap: () => Navigator.of(context)
                                  .pushNamed(AppRoutes.onboardingWhatsappSetup),
                            ),
                            const Divider(),
                            _ChecklistTile(
                              title: 'Configure calls',
                              subtitle: controller.callsConfigured
                                  ? 'Call follow-up rules configured'
                                  : 'Set missed & rejected call replies',
                              isDone: controller.callsConfigured,
                              onTap: () {
                                controller.markCallsConfigured(true);
                                Navigator.of(context)
                                    .pushNamed(AppRoutes.callEventTypes);
                              },
                            ),
                            const Divider(),
                            _ChecklistTile(
                              title: 'Review permissions',
                              subtitle: controller.permissionsReviewed
                                  ? 'Device permissions reviewed (Demo)'
                                  : 'Review Android SMS & Phone access',
                              isDone: controller.permissionsReviewed,
                              onTap: () => Navigator.of(context)
                                  .pushNamed(AppRoutes.onboardingPermissions),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      AppSecondaryButton(
                        label: 'Continue Setup Later',
                        onPressed: () {
                          if (Navigator.of(context).canPop()) {
                            Navigator.of(context).pop();
                          } else {
                            Navigator.of(context).pushNamedAndRemoveUntil(
                              AppRoutes.login,
                              (_) => false,
                            );
                          }
                        },
                      ),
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

class _ChecklistTile extends StatelessWidget {
  const _ChecklistTile({
    required this.title,
    required this.subtitle,
    required this.isDone,
    required this.onTap,
    this.isPending = false,
  });

  final String title;
  final String subtitle;
  final bool isDone;
  final bool isPending;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final IconData icon;
    final Color color;
    if (isDone) {
      icon = Icons.check_circle_rounded;
      color = AppColors.success;
    } else if (isPending) {
      icon = Icons.pending_outlined;
      color = AppColors.warning;
    } else {
      icon = Icons.radio_button_unchecked_rounded;
      color = AppColors.textSecondary;
    }

    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: color),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      trailing: isDone
          ? const StatusBadge(
              label: 'Done',
              variant: StatusBadgeVariant.success,
            )
          : const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
            ),
    );
  }
}

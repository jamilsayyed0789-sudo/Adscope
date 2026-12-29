import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';

/// Call error and empty states showcase (Stitch 5.8).
class CallStatesScreen extends StatelessWidget {
  const CallStatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Call Error & Empty States')),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            ResponsiveBody(
              child: Column(
                children: [
                  AppCard(
                    borderColor: AppColors.error.withValues(alpha: 0.4),
                    child: AppErrorState(
                      title: 'Phone Permission Not Granted',
                      description:
                          'READ_PHONE_STATE is required before Android call events can be detected.',
                      retryLabel: 'Review Permissions',
                      onRetry: () => Navigator.of(context)
                          .pushNamed(AppRoutes.callPermissions),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    borderColor: AppColors.warning.withValues(alpha: 0.4),
                    child: AppErrorState(
                      title: 'Call Log Access Restricted',
                      description:
                          'Missed or outgoing call number detection is limited by Android OEM and Play policies.',
                      retryLabel: 'Check Call Permissions',
                      onRetry: () => Navigator.of(context)
                          .pushNamed(AppRoutes.callPermissions),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    borderColor: AppColors.error.withValues(alpha: 0.4),
                    child: AppErrorState(
                      title: 'WhatsApp Response Unavailable',
                      description:
                          'WhatsApp follow-ups require Meta Business Platform connection, opt-in consent, and an approved template.',
                      retryLabel: 'Check WhatsApp Setup',
                      onRetry: () => Navigator.of(context)
                          .pushNamed(AppRoutes.whatsappConnection),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    borderColor: AppColors.error.withValues(alpha: 0.4),
                    child: AppErrorState(
                      title: 'SMS Fallback Failed',
                      description:
                          'Could not dispatch SMS follow-up because SMS permissions or quota are unavailable.',
                      retryLabel: 'Review SMS Permissions',
                      onRetry: () => Navigator.of(context)
                          .pushNamed(AppRoutes.smsPermissions),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    borderColor: AppColors.warning.withValues(alpha: 0.4),
                    child: AppErrorState(
                      title: 'Background Detection Paused',
                      description:
                          'Battery optimization may stop call-state listeners when the app is idle.',
                      retryLabel: 'Android Permissions Guide',
                      onRetry: () => Navigator.of(context)
                          .pushNamed(AppRoutes.androidPermissions),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    child: AppEmptyState(
                      icon: Icons.phone_callback_outlined,
                      title: 'No Call Rules Created',
                      description:
                          'Set up an automated SMS or eligible WhatsApp reply for missed or incoming calls.',
                      actionLabel: 'Create Call Automation',
                      onAction: () => Navigator.of(context)
                          .pushNamed(AppRoutes.callEventTypes),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    child: AppEmptyState(
                      icon: Icons.call_missed_outlined,
                      title: 'No Call Events Detected',
                      description:
                          'Missed, incoming, and rejected call automation logs will appear here.',
                      actionLabel: 'View Call Rules',
                      onAction: () => Navigator.of(context)
                          .pushNamed(AppRoutes.callRulesList),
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

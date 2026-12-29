import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';

/// Empty and error states reference screen matching Stitch 3.8_sms_empty_error_states.
class SmsStatesScreen extends StatelessWidget {
  const SmsStatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('SMS Empty & Error States')),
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
                      title: 'Monthly SMS Quota Exhausted',
                      description:
                          'You have reached your monthly SMS automation limit. Upgrade your plan to resume replies.',
                      retryLabel: 'View Usage',
                      onRetry: () => Navigator.of(context)
                          .pushNamed(AppRoutes.smsUsageDashboard),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    borderColor: AppColors.warning.withValues(alpha: 0.4),
                    child: AppErrorState(
                      title: 'Permission Not Granted',
                      description:
                          'Android SMS permissions are required before device-based SMS triggers can run.',
                      retryLabel: 'Review Permissions',
                      onRetry: () => Navigator.of(context)
                          .pushNamed(AppRoutes.smsPermissions),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    borderColor: AppColors.error.withValues(alpha: 0.4),
                    child: AppErrorState(
                      title: 'SMS Sending Failed',
                      description:
                          'Carrier or SIM network rejected the outgoing automated SMS. Check device signal or logs.',
                      retryLabel: 'View SMS Activity',
                      onRetry: () => Navigator.of(context)
                          .pushNamed(AppRoutes.smsActivityHistory),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    child: AppEmptyState(
                      icon: Icons.sms_outlined,
                      title: 'No Automations Created',
                      description:
                          'Create your first incoming SMS or keyword rule to automate replies.',
                      actionLabel: 'Create SMS Automation',
                      onAction: () => Navigator.of(context)
                          .pushNamed(AppRoutes.smsCreateRule),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    child: AppEmptyState(
                      icon: Icons.history_rounded,
                      title: 'No SMS Activity',
                      description:
                          'Triggered SMS replies and delivery statuses will appear here once rules run.',
                      actionLabel: 'View Rules',
                      onAction: () => Navigator.of(context)
                          .pushNamed(AppRoutes.smsRulesList),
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

import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';

/// Empty and error states reference screen matching Stitch 7.3.
class AutomationActivityStatesScreen extends StatelessWidget {
  const AutomationActivityStatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Empty & Error States')),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            ResponsiveBody(
              child: Column(
                children: [
                  AppCard(
                    child: AppEmptyState(
                      icon: Icons.bolt_outlined,
                      title: 'No Automations Created',
                      description:
                          'Create your first SMS, WhatsApp, or Call automation rule.',
                      actionLabel: 'Choose Automation Type',
                      onAction: () => Navigator.of(context)
                          .pushNamed(AppRoutes.chooseAutomationType),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    child: AppEmptyState(
                      icon: Icons.history_rounded,
                      title: 'No Activity Found',
                      description:
                          'Customer triggers and automated replies will appear here.',
                      actionLabel: 'Back to Activity',
                      onAction: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    child: AppEmptyState(
                      icon: Icons.search_off_rounded,
                      title: 'No Search Results',
                      description:
                          'No rules or activity logs matched your query or selected filters.',
                      actionLabel: 'Reset Filters',
                      onAction: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    borderColor: AppColors.error.withValues(alpha: 0.4),
                    child: AppErrorState(
                      title: 'Automation Failed',
                      description:
                          'One or more automated replies failed due to missing permissions or exhausted quota.',
                      retryLabel: 'Check Permissions',
                      onRetry: () => Navigator.of(context)
                          .pushNamed(AppRoutes.androidPermissions),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    borderColor: AppColors.warning.withValues(alpha: 0.4),
                    child: AppErrorState(
                      title: 'No Internet Connection',
                      description:
                          'WhatsApp Cloud API rules and billing sync require an active network connection.',
                      retryLabel: 'Retry Sync',
                      onRetry: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    borderColor: AppColors.error.withValues(alpha: 0.4),
                    child: AppErrorState(
                      title: 'Activity History Unavailable',
                      description:
                          'Unable to load execution logs right now. Please try again.',
                      retryLabel: 'Try Again',
                      onRetry: () => Navigator.of(context).pop(),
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

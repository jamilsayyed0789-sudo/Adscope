import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';

/// Connection, template, and quota states reference screen (Stitch 4.9).
class WhatsappStatesScreen extends StatelessWidget {
  const WhatsappStatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('WhatsApp States')),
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
                      title: 'WhatsApp Not Connected',
                      description:
                          'Link your Meta WhatsApp Business Platform account before enabling automated replies.',
                      retryLabel: 'Connect Account',
                      onRetry: () => Navigator.of(context)
                          .pushNamed(AppRoutes.whatsappConnection),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    borderColor: AppColors.warning.withValues(alpha: 0.4),
                    child: AppErrorState(
                      title: 'Connection Expired',
                      description:
                          'Your Meta Business token has expired. Re-authenticate to resume Cloud API messaging.',
                      retryLabel: 'Reconnect Meta Account',
                      onRetry: () => Navigator.of(context)
                          .pushNamed(AppRoutes.whatsappConnection),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    borderColor: AppColors.warning.withValues(alpha: 0.4),
                    child: AppErrorState(
                      title: 'Template Pending Approval',
                      description:
                          'Meta is reviewing this message template. Rules using it will activate once approved.',
                      retryLabel: 'Check Templates',
                      onRetry: () => Navigator.of(context)
                          .pushNamed(AppRoutes.whatsappTemplates),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    borderColor: AppColors.error.withValues(alpha: 0.4),
                    child: AppErrorState(
                      title: 'Template Rejected by Meta',
                      description:
                          'Marketing templates require clear opt-out instructions and Meta policy compliance.',
                      retryLabel: 'View Templates',
                      onRetry: () => Navigator.of(context)
                          .pushNamed(AppRoutes.whatsappTemplates),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    borderColor: AppColors.error.withValues(alpha: 0.4),
                    child: AppErrorState(
                      title: 'Message Sending Failed',
                      description:
                          'Customer is outside the 24-hour service window or has not opted in.',
                      retryLabel: 'View Message History',
                      onRetry: () => Navigator.of(context)
                          .pushNamed(AppRoutes.whatsappHistory),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    borderColor: AppColors.warning.withValues(alpha: 0.4),
                    child: AppErrorState(
                      title: 'Usage Limit Reached',
                      description:
                          'Your WhatsApp Business conversation tier or monthly spend cap has been reached.',
                      retryLabel: 'View Usage & Billing',
                      onRetry: () => Navigator.of(context)
                          .pushNamed(AppRoutes.whatsappUsage),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    child: AppEmptyState(
                      icon: Icons.chat_bubble_outline_rounded,
                      title: 'No Message History',
                      description:
                          'Delivered, read, and failed WhatsApp automation logs will appear here.',
                      actionLabel: 'Create Automation',
                      onAction: () => Navigator.of(context)
                          .pushNamed(AppRoutes.whatsappCreateRule),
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

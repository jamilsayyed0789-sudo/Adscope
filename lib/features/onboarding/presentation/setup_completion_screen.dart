import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import 'onboarding_controller.dart';

/// Final onboarding completion screen (Stitch 10.9) showing honest step statuses.
class SetupCompletionScreen extends StatelessWidget {
  const SetupCompletionScreen({
    super.key,
    required this.controller,
  });

  final OnboardingController controller;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final businessName = controller.businessProfile.businessName.isNotEmpty
        ? controller.businessProfile.businessName
        : 'Your Business';

    final selectedChannels = [
      if (controller.smsSelected) 'SMS',
      if (controller.whatsappSelected) 'WhatsApp',
      if (controller.callSelected) 'Calls',
    ].join(', ');

    final waLabel = switch (controller.whatsappState) {
      OnboardingWhatsappState.notConnected => 'Not Connected',
      OnboardingWhatsappState.pending => 'Pending Meta OAuth',
      OnboardingWhatsappState.error => 'Error',
    };

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: ResponsiveBody(
              child: AppCard(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: const BoxDecoration(
                        color: AppColors.successContainer,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_circle_outline_rounded,
                        color: AppColors.success,
                        size: 44,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    StatusBadge(
                      label:
                          'Setup Progress: ${controller.completedChecklistCount} / 5',
                      variant: StatusBadgeVariant.secondary,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      "You're All Set!",
                      style: textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '$businessName onboarding is saved. Any remaining steps can be finished from your Setup Checklist.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const Divider(),
                    const SizedBox(height: AppSpacing.md),
                    _StatusRow(
                      label: 'Business Profile',
                      value: controller.businessProfileCompleted
                          ? 'Completed'
                          : 'Incomplete',
                    ),
                    const SizedBox(height: AppSpacing.xs + 2),
                    _StatusRow(
                      label: 'Selected Channels',
                      value:
                          selectedChannels.isEmpty ? 'None' : selectedChannels,
                    ),
                    const SizedBox(height: AppSpacing.xs + 2),
                    _StatusRow(
                      label: 'Permissions',
                      value: controller.permissionsReviewed
                          ? 'Reviewed (Demo)'
                          : 'Pending',
                    ),
                    const SizedBox(height: AppSpacing.xs + 2),
                    _StatusRow(
                      label: 'WhatsApp Connection',
                      value: waLabel,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AppPrimaryButton(
                      label: 'Continue to Login',
                      icon: Icons.login_rounded,
                      onPressed: () {
                        Navigator.of(context).pushNamedAndRemoveUntil(
                          AppRoutes.login,
                          (_) => false,
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppSecondaryButton(
                      label: 'View Setup Checklist',
                      onPressed: () {
                        Navigator.of(context)
                            .pushNamed(AppRoutes.firstTimeDashboard);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.labelMedium,
          ),
        ),
      ],
    );
  }
}

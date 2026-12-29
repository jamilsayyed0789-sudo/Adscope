import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import 'onboarding_controller.dart';
import 'widgets/onboarding_step_header.dart';

/// Step 4 of setup wizard: WhatsApp Business Platform intro & setup (Stitch 10.7).
class WhatsappSetupScreen extends StatelessWidget {
  const WhatsappSetupScreen({
    super.key,
    required this.controller,
  });

  final OnboardingController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('WhatsApp Setup')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final state = controller.whatsappState;

            return SingleChildScrollView(
              child: ResponsiveBody(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const OnboardingStepHeader(
                      currentStep: 4,
                      totalSteps: 5,
                      title: 'Connect WhatsApp Business',
                      subtitle:
                          'Link your official Meta WhatsApp Business Platform account to automate customer replies.',
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Before You Connect',
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              StatusBadge(
                                label: switch (state) {
                                  OnboardingWhatsappState.notConnected =>
                                    'Not Connected',
                                  OnboardingWhatsappState.pending =>
                                    'Pending Meta OAuth',
                                  OnboardingWhatsappState.error =>
                                    'Connection Error',
                                },
                                variant: switch (state) {
                                  OnboardingWhatsappState.notConnected =>
                                    StatusBadgeVariant.neutral,
                                  OnboardingWhatsappState.pending =>
                                    StatusBadgeVariant.warning,
                                  OnboardingWhatsappState.error =>
                                    StatusBadgeVariant.error,
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          const _ChecklistRow(
                            text: 'A verified Meta Business Manager account',
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          const _ChecklistRow(
                            text: 'Dedicated business phone number for WABA',
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          const _ChecklistRow(
                            text: 'Approved message templates for outbound replies',
                          ),
                          if (state == OnboardingWhatsappState.pending) ...[
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              'Meta Embedded Signup requires backend OAuth; connection remains Pending until verified.',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: AppColors.warning),
                            ),
                          ],
                          if (state == OnboardingWhatsappState.error) ...[
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              'Unable to reach Meta Business API in offline/demo mode. Retry when backend is connected.',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: AppColors.error),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.xl),
                          AppSecondaryButton(
                            label: 'Connect WhatsApp Business',
                            icon: Icons.chat_bubble_outline_rounded,
                            onPressed: () => controller
                                .setWhatsappState(OnboardingWhatsappState.pending),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          TextButton(
                            onPressed: () => controller.setWhatsappState(
                              state == OnboardingWhatsappState.error
                                  ? OnboardingWhatsappState.notConnected
                                  : OnboardingWhatsappState.error,
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.textSecondary,
                            ),
                            child: Text(
                              state == OnboardingWhatsappState.error
                                  ? 'Reset Status'
                                  : 'Preview Error State',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    AppPrimaryButton(
                      label: 'Continue',
                      icon: Icons.arrow_forward_rounded,
                      onPressed: () {
                        Navigator.of(context)
                            .pushNamed(AppRoutes.onboardingSmsConfig);
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Center(
                      child: TextButton(
                        onPressed: () {
                          Navigator.of(context)
                              .pushNamed(AppRoutes.onboardingSmsConfig);
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.textSecondary,
                        ),
                        child: const Text('Skip for now'),
                      ),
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

class _ChecklistRow extends StatelessWidget {
  const _ChecklistRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.check_circle_outline_rounded,
          color: AppColors.secondary,
          size: 18,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
        ),
      ],
    );
  }
}

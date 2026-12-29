import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import 'onboarding_controller.dart';
import 'widgets/onboarding_step_header.dart';

/// Step 2 of setup wizard: select automation channels (Stitch 10.5).
class SelectChannelsScreen extends StatelessWidget {
  const SelectChannelsScreen({
    super.key,
    required this.controller,
  });

  final OnboardingController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Select Channels')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final hasAny = controller.smsSelected ||
                controller.whatsappSelected ||
                controller.callSelected;

            return SingleChildScrollView(
              child: ResponsiveBody(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const OnboardingStepHeader(
                      currentStep: 2,
                      totalSteps: 5,
                      title: 'What Do You Want to Automate?',
                      subtitle:
                          'Choose the channels you want Adsscope to automate for your business.',
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    _ChannelOptionCard(
                      icon: Icons.sms_outlined,
                      accent: AppColors.primary,
                      title: 'SMS Automation',
                      description:
                          'Auto-reply to incoming customer texts using keyword and schedule rules.',
                      selected: controller.smsSelected,
                      onChanged: (v) => controller.toggleChannel(sms: v),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _ChannelOptionCard(
                      icon: Icons.chat_bubble_outline_rounded,
                      accent: AppColors.secondary,
                      title: 'WhatsApp Business Platform',
                      description:
                          'Send approved templates and automated replies via official WABA.',
                      selected: controller.whatsappSelected,
                      onChanged: (v) => controller.toggleChannel(whatsapp: v),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _ChannelOptionCard(
                      icon: Icons.phone_callback_outlined,
                      accent: AppColors.warning,
                      title: 'Call Automation',
                      description:
                          'Follow up automatically when incoming customer calls are missed.',
                      selected: controller.callSelected,
                      onChanged: (v) => controller.toggleChannel(call: v),
                    ),
                    if (!hasAny) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Select at least one channel to continue.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.error,
                            ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    AppPrimaryButton(
                      label: 'Continue',
                      icon: Icons.arrow_forward_rounded,
                      onPressed: hasAny
                          ? () {
                              Navigator.of(context)
                                  .pushNamed(AppRoutes.onboardingPermissions);
                            }
                          : null,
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

class _ChannelOptionCard extends StatelessWidget {
  const _ChannelOptionCard({
    required this.icon,
    required this.accent,
    required this.title,
    required this.description,
    required this.selected,
    required this.onChanged,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String description;
  final bool selected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => onChanged(!selected),
      borderColor: selected ? accent : AppColors.border,
      backgroundColor: selected ? AppColors.surfaceElevated : AppColors.surface,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: Icon(icon, color: accent, size: 22),
          ),
          const SizedBox(width: AppSpacing.md),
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
          Checkbox(
            value: selected,
            onChanged: (v) => onChanged(v ?? false),
            activeColor: accent,
          ),
        ],
      ),
    );
  }
}

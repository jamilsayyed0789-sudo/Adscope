import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';

/// Channel picker screen faithful to Stitch 6.3_choose_automation_type.
class ChooseAutomationTypeScreen extends StatelessWidget {
  const ChooseAutomationTypeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Choose Automation Type')),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            ResponsiveBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select the communication channel for your new automation rule.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _ChannelChoiceCard(
                    icon: Icons.sms_outlined,
                    bg: AppColors.primaryContainer,
                    fg: AppColors.onPrimaryContainer,
                    title: 'SMS Automation',
                    description:
                        'Auto-reply to incoming SMS or keyword matches.',
                    onTap: () => Navigator.of(context)
                        .pushReplacementNamed(AppRoutes.smsCreateRule),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _ChannelChoiceCard(
                    icon: Icons.chat_outlined,
                    bg: AppColors.secondaryContainer,
                    fg: AppColors.onSecondaryContainer,
                    title: 'WhatsApp Automation',
                    description:
                        'Reply via official WhatsApp Business Platform.',
                    onTap: () => Navigator.of(context)
                        .pushReplacementNamed(AppRoutes.whatsappCreateRule),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _ChannelChoiceCard(
                    icon: Icons.phone_in_talk_outlined,
                    bg: AppColors.warningContainer,
                    fg: AppColors.onWarningContainer,
                    title: 'Call Automation',
                    description:
                        'Trigger follow-ups on missed, incoming, or rejected calls.',
                    onTap: () => Navigator.of(context)
                        .pushReplacementNamed(AppRoutes.callEventTypes),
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

class _ChannelChoiceCard extends StatelessWidget {
  const _ChannelChoiceCard({
    required this.icon,
    required this.bg,
    required this.fg,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final Color bg;
  final Color fg;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      borderColor: AppColors.borderSubtle,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: Icon(icon, color: fg, size: 24),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(description, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textSecondary,
          ),
        ],
      ),
    );
  }
}

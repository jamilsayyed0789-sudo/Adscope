import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../domain/call_models.dart';

/// Call event type selector matching Stitch 5.2_call_event_types.
class CallEventTypesScreen extends StatelessWidget {
  const CallEventTypesScreen({super.key});

  static const _events = [
    (
      CallEventType.incomingCall,
      'Incoming Call',
      'Trigger when a customer call starts ringing (requires READ_PHONE_STATE).',
      Icons.call_received_rounded,
      AppColors.primary,
    ),
    (
      CallEventType.missedCall,
      'Missed Call',
      'Follow up automatically when an incoming call goes unanswered.',
      Icons.call_missed_rounded,
      AppColors.warning,
    ),
    (
      CallEventType.rejectedCall,
      'Rejected Call',
      'Reply when you decline a call while busy (availability varies by OEM).',
      Icons.call_end_rounded,
      AppColors.error,
    ),
    (
      CallEventType.outgoingCall,
      'Outgoing Call',
      'Send a follow-up after an outgoing business call ends.',
      Icons.call_made_rounded,
      AppColors.secondary,
    ),
    (
      CallEventType.unansweredCall,
      'Unanswered Call',
      'Send a message when a call ends without connection.',
      Icons.phone_missed_outlined,
      AppColors.warning,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Select Call Event')),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            ResponsiveBody(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Choose which Android call event triggers this automation. Event availability depends on OS version and permissions.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  for (final (type, title, desc, icon, color) in _events) ...[
                    AppCard(
                      onTap: () => Navigator.of(context).pushNamed(
                        AppRoutes.callCreateRule,
                        arguments: type,
                      ),
                      borderColor: AppColors.borderSubtle,
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.16),
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radiusMd),
                            ),
                            child: Icon(icon, color: color, size: 22),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  style:
                                      Theme.of(context).textTheme.titleMedium,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  desc,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.textSecondary,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

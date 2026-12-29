import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../widgets/widgets.dart';
import '../../dashboard/domain/dashboard_models.dart';

/// Temporary placeholder screen for SMS, WhatsApp, and Call automation modules.
class ChannelPlaceholderScreen extends StatelessWidget {
  const ChannelPlaceholderScreen({
    super.key,
    required this.channel,
  });

  final AutomationChannelType channel;

  (String title, String description, IconData icon) _metadata() {
    return switch (channel) {
      AutomationChannelType.sms => (
          'SMS Automation',
          'SMS rules, reply editor, permissions, and delivery logs will be implemented in the next step.',
          Icons.sms_outlined,
        ),
      AutomationChannelType.whatsapp => (
          'WhatsApp Automation',
          'WhatsApp Business Platform connection, templates, and message rules will be implemented in an upcoming step.',
          Icons.chat_bubble_outline_rounded,
        ),
      AutomationChannelType.call => (
          'Call Automation',
          'Android call-event detection, missed call rules, and permissions will be implemented in an upcoming step.',
          Icons.phone_in_talk_outlined,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final (title, description, icon) = _metadata();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: Text(title)),
      body: ResponsiveBody(
        child: AppEmptyState(
          icon: icon,
          title: '$title Placeholder',
          description: description,
          actionLabel: 'Back to Dashboard',
          onAction: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../widgets/widgets.dart';

/// Temporary placeholder screen for dashboard notifications.
class NotificationsPlaceholderScreen extends StatelessWidget {
  const NotificationsPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Notifications')),
      body: ResponsiveBody(
        child: AppEmptyState(
          icon: Icons.notifications_none_rounded,
          title: 'Notifications Placeholder',
          description:
              'Automation alerts, quota warnings, and billing notifications will appear here.',
          actionLabel: 'Back to Dashboard',
          onAction: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }
}

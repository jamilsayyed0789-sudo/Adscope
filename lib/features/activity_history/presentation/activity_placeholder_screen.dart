import 'package:flutter/material.dart';

import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';

/// Temporary placeholder for the Activity History tab.
class ActivityPlaceholderScreen extends StatelessWidget {
  const ActivityPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: const [
        ResponsiveBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeading(
                title: 'Activity History',
                subtitle: 'Delivery logs and triggered automation events',
              ),
              SizedBox(height: AppSpacing.md),
              AppEmptyState(
                icon: Icons.history_rounded,
                title: 'Activity Placeholder',
                description:
                    'Filterable SMS, WhatsApp, and Call execution logs will be displayed here.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

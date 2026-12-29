import 'package:flutter/material.dart';

import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';

/// Temporary placeholder for the Automations tab.
class AutomationsPlaceholderScreen extends StatelessWidget {
  const AutomationsPlaceholderScreen({super.key});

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
                title: 'Automations',
                subtitle: 'Manage SMS, WhatsApp, and Call workflows',
              ),
              SizedBox(height: AppSpacing.md),
              AppEmptyState(
                icon: Icons.bolt_outlined,
                title: 'Automations Placeholder',
                description:
                    'Create, toggle, and inspect automation rules across all channels here.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

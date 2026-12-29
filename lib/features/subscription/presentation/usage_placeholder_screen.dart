import 'package:flutter/material.dart';

import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';

/// Temporary placeholder for the Subscription & Usage tab.
class UsagePlaceholderScreen extends StatelessWidget {
  const UsagePlaceholderScreen({super.key});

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
                title: 'Usage & Plan',
                subtitle: 'Message quotas and subscription status',
              ),
              SizedBox(height: AppSpacing.md),
              AppEmptyState(
                icon: Icons.bar_chart_rounded,
                title: 'Usage & Plan Placeholder',
                description:
                    'Monthly quota consumption, plan comparison, and billing history will appear here.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

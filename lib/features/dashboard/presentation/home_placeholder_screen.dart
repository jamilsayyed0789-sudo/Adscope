import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';

/// Temporary placeholder for the Home / Dashboard tab.
class HomePlaceholderScreen extends StatelessWidget {
  const HomePlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        ResponsiveBody(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Dashboard Overview',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const StatusBadge(
                          label: 'Foundation Ready',
                          variant: StatusBadgeVariant.secondary,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Business metrics, channel health, and recent automation summaries will appear here.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              const SectionHeading(
                title: 'Channels',
                subtitle: 'SMS, WhatsApp Business, and Call automations',
              ),
              const SizedBox(height: AppSpacing.md),
              const AppEmptyState(
                icon: Icons.dashboard_customize_outlined,
                title: 'Home Dashboard Placeholder',
                description:
                    'Authentication and live dashboard modules will be connected in upcoming steps.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

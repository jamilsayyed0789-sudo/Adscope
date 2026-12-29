import 'package:flutter/material.dart';

import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';

/// Temporary placeholder for the Profile & Settings tab.
class ProfilePlaceholderScreen extends StatelessWidget {
  const ProfilePlaceholderScreen({super.key});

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
                title: 'Profile & Settings',
                subtitle: 'Business details, permissions, and support',
              ),
              SizedBox(height: AppSpacing.md),
              AppEmptyState(
                icon: Icons.person_outline_rounded,
                title: 'Profile Placeholder',
                description:
                    'Account settings, business profile, Android permissions checklist, and help center will live here.',
              ),
            ],
          ),
        ),
      ],
    );
  }
}

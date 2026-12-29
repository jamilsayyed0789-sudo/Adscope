import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';

/// Legal, Privacy Policy & Terms screen faithful to Stitch 9.5_legal_support.
class LegalSupportScreen extends StatelessWidget {
  const LegalSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Help, Privacy & Terms')),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            ResponsiveBody(
              child: Column(
                children: [
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Privacy Policy', style: textTheme.titleMedium),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Adsscope processes customer phone numbers and message templates strictly to execute automations enabled by your business. Permissions for SMS and Call State are requested only when needed.',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Terms & Conditions',
                          style: textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Business users are responsible for obtaining customer opt-in consent and complying with local telecom regulations and Meta WhatsApp Business Platform policies.',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Data Security', style: textTheme.titleMedium),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Credentials are never stored in plain text, and payment card numbers are never stored locally on the device.',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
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

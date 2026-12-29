import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import 'profile_controller.dart';

/// Notification preferences screen faithful to Stitch 9.4_notification_settings.
class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({
    super.key,
    required this.controller,
  });

  final ProfileController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Notification Settings')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final prefs = controller.notifications;

            return ListView(
              padding: EdgeInsets.zero,
              children: [
                ResponsiveBody(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SectionHeading(
                        title: 'Automation Alerts',
                        subtitle: 'Control channel execution notifications',
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppCard(
                        padding: EdgeInsets.zero,
                        borderColor: AppColors.borderSubtle,
                        child: Column(
                          children: [
                            SwitchListTile(
                              title: const Text('SMS automation alerts'),
                              subtitle: const Text(
                                'Notify when SMS auto-replies are sent',
                              ),
                              value: prefs.smsAlerts,
                              onChanged: (v) => controller.updateNotifications(
                                prefs.copyWith(smsAlerts: v),
                              ),
                            ),
                            const Divider(),
                            SwitchListTile(
                              title: const Text('WhatsApp automation alerts'),
                              subtitle: const Text(
                                'Notify for Meta Cloud API replies',
                              ),
                              value: prefs.whatsappAlerts,
                              onChanged: (v) => controller.updateNotifications(
                                prefs.copyWith(whatsappAlerts: v),
                              ),
                            ),
                            const Divider(),
                            SwitchListTile(
                              title: const Text('Call automation alerts'),
                              subtitle: const Text(
                                'Notify when call follow-ups trigger',
                              ),
                              value: prefs.callAlerts,
                              onChanged: (v) => controller.updateNotifications(
                                prefs.copyWith(callAlerts: v),
                              ),
                            ),
                            const Divider(),
                            SwitchListTile(
                              title: const Text('Failed automation alerts'),
                              subtitle: const Text(
                                'Immediate alert when delivery fails',
                              ),
                              value: prefs.failedAlerts,
                              onChanged: (v) => controller.updateNotifications(
                                prefs.copyWith(failedAlerts: v),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      const SectionHeading(
                        title: 'Usage & Subscription',
                        subtitle: 'Quotas, renewals, and product updates',
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppCard(
                        padding: EdgeInsets.zero,
                        borderColor: AppColors.borderSubtle,
                        child: Column(
                          children: [
                            SwitchListTile(
                              title: const Text('Usage notifications'),
                              value: prefs.usageNotifications,
                              onChanged: (v) => controller.updateNotifications(
                                prefs.copyWith(usageNotifications: v),
                              ),
                            ),
                            const Divider(),
                            SwitchListTile(
                              title: const Text('Low SMS balance warnings'),
                              value: prefs.lowSmsWarnings,
                              onChanged: (v) => controller.updateNotifications(
                                prefs.copyWith(lowSmsWarnings: v),
                              ),
                            ),
                            const Divider(),
                            SwitchListTile(
                              title: const Text('Subscription notifications'),
                              value: prefs.subscriptionNotifications,
                              onChanged: (v) => controller.updateNotifications(
                                prefs.copyWith(subscriptionNotifications: v),
                              ),
                            ),
                            const Divider(),
                            SwitchListTile(
                              title: const Text('Product updates'),
                              value: prefs.productUpdates,
                              onChanged: (v) => controller.updateNotifications(
                                prefs.copyWith(productUpdates: v),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      const SectionHeading(
                        title: 'Account & Security',
                        subtitle: 'Mandatory protection alerts',
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppCard(
                        padding: EdgeInsets.zero,
                        borderColor: AppColors.borderSubtle,
                        child: SwitchListTile(
                          title: const Text('Security notifications'),
                          subtitle: const Text(
                            'Always enabled for sign-in, password, and account protection alerts.',
                          ),
                          value: prefs.securityAlerts,
                          onChanged: null,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

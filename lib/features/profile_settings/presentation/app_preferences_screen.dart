import 'package:flutter/material.dart';

import '../../../core/config/app_config.dart';
import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import 'profile_controller.dart';

/// App Preferences screen covering notification preferences, language selection
/// structure, active theme info, app version, and safe temporary cache clearing.
class AppPreferencesScreen extends StatelessWidget {
  const AppPreferencesScreen({
    super.key,
    required this.controller,
  });

  final ProfileController controller;

  void _clearTemporaryCache(BuildContext context) {
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Temporary image cache cleared.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('App Preferences')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final prefs = controller.appPreferences;

            return ListView(
              padding: EdgeInsets.zero,
              children: [
                ResponsiveBody(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppCard(
                        padding: EdgeInsets.zero,
                        borderColor: AppColors.borderSubtle,
                        child: Column(
                          children: [
                            ListTile(
                              leading: const Icon(
                                Icons.notifications_active_outlined,
                                color: AppColors.secondary,
                              ),
                              title: const Text('Notification Preferences'),
                              subtitle: const Text(
                                'Automation, usage, billing & mandatory security alerts',
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () => Navigator.of(context)
                                  .pushNamed(AppRoutes.notificationSettings),
                            ),
                            const Divider(),
                            ListTile(
                              leading: const Icon(
                                Icons.dark_mode_outlined,
                                color: AppColors.primary,
                              ),
                              title: const Text('Theme'),
                              subtitle: const Text(
                                'Adsscope Dark (#0B1020) — active',
                              ),
                            ),
                            const Divider(),
                            ListTile(
                              leading: const Icon(
                                Icons.language_rounded,
                                color: AppColors.secondary,
                              ),
                              title: const Text('Language'),
                              subtitle: Text(
                                '${prefs.languageLabel} (multilingual support ready)',
                              ),
                              trailing: DropdownButton<String>(
                                value: prefs.languageCode,
                                underline: const SizedBox.shrink(),
                                dropdownColor: AppColors.surface,
                                items: const [
                                  DropdownMenuItem(
                                    value: 'en',
                                    child: Text('English'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'hi',
                                    child: Text('Hindi (Preview)'),
                                  ),
                                ],
                                onChanged: (code) {
                                  if (code == null) return;
                                  controller.updateAppPreferences(
                                    prefs.copyWith(languageCode: code),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      AppCard(
                        padding: EdgeInsets.zero,
                        borderColor: AppColors.borderSubtle,
                        child: Column(
                          children: [
                            ListTile(
                              leading: const Icon(Icons.info_outline_rounded),
                              title: const Text('App Version'),
                              subtitle: Text(
                                '${AppConfig.appName} v1.0.0+1',
                                style: textTheme.bodySmall,
                              ),
                            ),
                            const Divider(),
                            ListTile(
                              leading: const Icon(Icons.cleaning_services_outlined),
                              title: const Text('Clear Temporary Cache'),
                              subtitle: const Text(
                                'Clears in-memory image cache safely',
                              ),
                              onTap: () => _clearTemporaryCache(context),
                            ),
                          ],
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

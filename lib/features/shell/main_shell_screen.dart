import 'package:flutter/material.dart';

import '../../core/router/app_routes.dart';
import '../../core/services/supabase_service.dart';
import '../../widgets/adsscope_bottom_nav_bar.dart';
import '../../widgets/app_confirmation_dialog.dart';
import '../activity_history/presentation/activity_controller.dart';
import '../activity_history/presentation/activity_history_screen.dart';
import '../auth/presentation/auth_controller.dart';
import '../automations/presentation/all_automations_screen.dart';
import '../automations/presentation/unified_automations_controller.dart';
import '../dashboard/data/dashboard_repository.dart';
import '../dashboard/data/supabase_dashboard_repository.dart';
import '../dashboard/domain/dashboard_models.dart';
import '../dashboard/presentation/dashboard_controller.dart';
import '../dashboard/presentation/dashboard_screen.dart';
import '../notifications/presentation/notifications_controller.dart';
import '../profile_settings/presentation/profile_controller.dart';
import '../profile_settings/presentation/profile_settings_screen.dart';
import '../subscription/presentation/subscription_controller.dart';
import '../subscription/presentation/usage_plan_screen.dart';

/// Root navigation shell hosting the 5 primary bottom navigation tabs.
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({
    super.key,
    required this.authController,
    required this.automationsController,
    required this.activityController,
    required this.subscriptionController,
    required this.profileController,
    this.notificationsController,
  });

  final AuthController authController;
  final UnifiedAutomationsController automationsController;
  final ActivityController activityController;
  final SubscriptionController subscriptionController;
  final ProfileController profileController;
  final NotificationsController? notificationsController;

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;
  late final DashboardController _dashboardController;

  static const List<String> _titles = [
    'Adsscope',
    'My Automations',
    'Activity History',
    'Usage',
    'Profile',
  ];

  @override
  void initState() {
    super.initState();
    final user = widget.authController.currentUser;
    _dashboardController = DashboardController(
      repository: SupabaseService.isInitialized
          ? SupabaseDashboardRepository()
          : const LiveDashboardRepository(),
      userName: user?.fullName ?? 'Adsscope User',
      businessName: user?.businessName ?? 'My Business',
    );
  }

  @override
  void dispose() {
    _dashboardController.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
  }

  void _openChannel(AutomationChannelType channel) {
    switch (channel) {
      case AutomationChannelType.sms:
        Navigator.of(context).pushNamed(AppRoutes.smsDashboard);
      case AutomationChannelType.whatsapp:
        Navigator.of(context).pushNamed(AppRoutes.whatsappDashboard);
      case AutomationChannelType.call:
        Navigator.of(context).pushNamed(AppRoutes.callDashboard);
    }
  }

  void _openNotifications() {
    Navigator.of(context).pushNamed(AppRoutes.notifications);
  }

  Future<void> _confirmSignOut() async {
    final confirmed = await showAppConfirmationDialog(
      context,
      title: 'Sign Out',
      message: 'Are you sure you want to sign out of this demo session?',
      confirmLabel: 'Sign Out',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    await widget.notificationsController?.cleanupOnLogout();
    await widget.authController.logout();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.login,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      widget.notificationsController == null
          ? DashboardScreen(
              controller: _dashboardController,
              onSelectTab: _selectTab,
              onOpenChannel: _openChannel,
              onOpenNotifications: _openNotifications,
            )
          : ListenableBuilder(
              listenable: widget.notificationsController!,
              builder: (context, _) => DashboardScreen(
                controller: _dashboardController,
                onSelectTab: _selectTab,
                onOpenChannel: _openChannel,
                onOpenNotifications: _openNotifications,
                unreadNotificationCount:
                    widget.notificationsController!.unreadCount,
              ),
            ),
      AllAutomationsScreen(controller: widget.automationsController),
      ActivityHistoryScreen(controller: widget.activityController),
      UsagePlanScreen(controller: widget.subscriptionController),
      ProfileSettingsScreen(
        controller: widget.profileController,
        onSelectTab: _selectTab,
        onLogoutRequested: _confirmSignOut,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
        actions: [
          IconButton(
            onPressed: _confirmSignOut,
            tooltip: 'Sign Out',
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: AdsscopeBottomNavBar(
        currentIndex: _currentIndex,
        onTap: _selectTab,
      ),
    );
  }
}

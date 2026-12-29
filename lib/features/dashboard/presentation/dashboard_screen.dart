import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../domain/dashboard_models.dart';
import 'dashboard_controller.dart';
import 'widgets/automation_channel_card.dart';
import 'widgets/dashboard_header.dart';
import 'widgets/monthly_usage_card.dart';
import 'widgets/overview_stats_grid.dart';
import 'widgets/quick_actions_grid.dart';
import 'widgets/recent_activity_section.dart';
import 'widgets/subscription_summary_card.dart';

/// Main Adsscope dashboard screen faithful to Stitch 2.1_main_dashboard.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    required this.onSelectTab,
    required this.onOpenChannel,
    required this.onOpenNotifications,
    this.unreadNotificationCount = 0,
  });

  final DashboardController controller;
  final ValueChanged<int> onSelectTab;
  final ValueChanged<AutomationChannelType> onOpenChannel;
  final VoidCallback onOpenNotifications;
  final int unreadNotificationCount;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entryController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _entryController,
      curve: Curves.easeOut,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.02),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _entryController, curve: Curves.easeOutCubic),
    );

    if (widget.controller.state == DashboardViewState.loading) {
      widget.controller.loadDashboard();
    }
    _entryController.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _entryController.value = 1.0;
    }
  }

  @override
  void dispose() {
    _entryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        return switch (widget.controller.state) {
          DashboardViewState.loading => const AppDashboardSkeleton(),
          DashboardViewState.error => AppErrorState(
              description: widget.controller.errorMessage ??
                  'Unable to load dashboard data.',
              onRetry: () => widget.controller.loadDashboard(),
            ),
          DashboardViewState.empty => AppEmptyState(
              icon: Icons.dashboard_outlined,
              title: 'No Dashboard Activity Yet',
              description:
                  'Create your first SMS, WhatsApp, or Call automation to see metrics here.',
              actionLabel: 'Reload Sample Data',
              onAction: () => widget.controller.loadDashboard(),
            ),
          DashboardViewState.loaded => _buildLoadedContent(
              widget.controller.data!,
            ),
        };
      },
    );
  }

  Widget _buildLoadedContent(DashboardData data) {
    return RefreshIndicator(
      color: AppColors.primary,
      backgroundColor: AppColors.surface,
      onRefresh: () => widget.controller.loadDashboard(),
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              ResponsiveBody(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DashboardHeader(
                      userName: data.userName,
                      businessName: data.businessName,
                      onAvatarTap: () => widget.onSelectTab(4),
                      onNotificationsTap: widget.onOpenNotifications,
                      unreadNotificationCount: widget.unreadNotificationCount,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    const SectionHeading(
                      title: 'Overview',
                      subtitle: 'This month',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    OverviewStatsGrid(stats: data.overview),
                    const SizedBox(height: AppSpacing.xl),
                    const SectionHeading(title: 'Automation Channels'),
                    const SizedBox(height: AppSpacing.md),
                    for (var i = 0; i < data.channels.length; i++) ...[
                      AutomationChannelCard(
                        summary: data.channels[i],
                        onToggle: (enabled) => widget.controller.toggleChannel(
                          data.channels[i].channel,
                          enabled,
                        ),
                        onManageTap: () =>
                            widget.onOpenChannel(data.channels[i].channel),
                      ),
                      if (i < data.channels.length - 1)
                        const SizedBox(height: AppSpacing.md),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    MonthlyUsageCard(
                      usage: data.usage,
                      onDetailsTap: () => widget.onSelectTab(3),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    SubscriptionSummaryCard(
                      usage: data.usage,
                      onUpgradeTap: () => widget.onSelectTab(3),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    RecentActivitySection(
                      activities: data.recentActivities,
                      onViewAll: () => widget.onSelectTab(2),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    const SectionHeading(title: 'Quick Actions'),
                    const SizedBox(height: AppSpacing.md),
                    QuickActionsGrid(
                      onCreateSms: () =>
                          widget.onOpenChannel(AutomationChannelType.sms),
                      onCreateWhatsApp: () =>
                          widget.onOpenChannel(AutomationChannelType.whatsapp),
                      onCreateCall: () =>
                          widget.onOpenChannel(AutomationChannelType.call),
                      onViewActivity: () => widget.onSelectTab(2),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

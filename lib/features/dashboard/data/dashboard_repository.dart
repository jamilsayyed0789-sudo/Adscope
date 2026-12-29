import '../domain/dashboard_models.dart';

/// Contract for fetching dashboard data (backed by sample data until API integration).
abstract interface class DashboardRepository {
  Future<DashboardData?> fetchDashboard({
    required String userName,
    required String businessName,
    bool simulateEmpty = false,
    bool simulateError = false,
  });
}

/// Structured sample data repository for the Stitch-aligned dashboard.
class SampleDashboardRepository implements DashboardRepository {
  SampleDashboardRepository({
    this.latency = const Duration(milliseconds: 300),
  });

  final Duration latency;

  @override
  Future<DashboardData?> fetchDashboard({
    required String userName,
    required String businessName,
    bool simulateEmpty = false,
    bool simulateError = false,
  }) async {
    await Future<void>.delayed(latency);

    if (simulateError) {
      throw Exception('Unable to load dashboard sample data.');
    }
    if (simulateEmpty) {
      return null;
    }

    return DashboardData(
      userName: userName,
      businessName: businessName,
      overview: const DashboardOverviewStats(
        activeAutomations: 12,
        messagesSent: 180,
        successfulReplies: 165,
        failedAutomations: 3,
        remainingSmsQuota: 320,
        whatsappSent: 245,
      ),
      channels: const [
        ChannelSummary(
          channel: AutomationChannelType.sms,
          title: 'SMS Automation',
          description: 'Auto-replies to incoming SMS',
          statusLabel: 'Active',
          isActive: true,
          activeRulesCount: 5,
          actionLabel: 'Open SMS',
        ),
        ChannelSummary(
          channel: AutomationChannelType.whatsapp,
          title: 'WhatsApp Automation',
          description: 'WhatsApp Business Platform',
          statusLabel: 'Connected',
          isActive: true,
          activeRulesCount: 4,
          actionLabel: 'Open WhatsApp',
        ),
        ChannelSummary(
          channel: AutomationChannelType.call,
          title: 'Call Event Automation',
          description: 'Missed & rejected call replies',
          statusLabel: 'Active',
          isActive: true,
          activeRulesCount: 3,
          actionLabel: 'Open Calls',
        ),
      ],
      usage: const MonthlyUsageSummary(
        smsQuota: 500,
        smsUsed: 180,
        smsRemaining: 320,
        whatsappQuota: 500,
        whatsappUsed: 245,
        planName: 'Standard',
        renewalDateLabel: 'Jan 15, 2027 (Sample)',
        monthlyBars: [
          MonthlyBarPoint(monthLabel: 'Jul', fraction: 0.45),
          MonthlyBarPoint(monthLabel: 'Aug', fraction: 0.58),
          MonthlyBarPoint(monthLabel: 'Sep', fraction: 0.65),
          MonthlyBarPoint(monthLabel: 'Oct', fraction: 0.72),
          MonthlyBarPoint(monthLabel: 'Nov', fraction: 0.85),
          MonthlyBarPoint(
            monthLabel: 'Dec',
            fraction: 0.95,
            isCurrentMonth: true,
          ),
        ],
      ),
      recentActivities: const [
        RecentActivityItem(
          id: 'act-1',
          channel: AutomationChannelType.whatsapp,
          eventType: 'Store Hours Inquiry',
          maskedCustomerNumber: '+91 ••••• 9104',
          automationAction: 'WhatsApp · 2m ago',
          dateTimeLabel: 'Today, 10:42 AM',
          statusLabel: 'Delivered',
          isSuccess: true,
        ),
        RecentActivityItem(
          id: 'act-2',
          channel: AutomationChannelType.sms,
          eventType: 'Missed Call Follow-up',
          maskedCustomerNumber: '+91 ••••• 4821',
          automationAction: 'SMS · 14m ago',
          dateTimeLabel: 'Today, 10:28 AM',
          statusLabel: 'Sent',
          isSuccess: true,
        ),
        RecentActivityItem(
          id: 'act-3',
          channel: AutomationChannelType.call,
          eventType: 'Missed Call Trigger',
          maskedCustomerNumber: '+91 ••••• 3378',
          automationAction: 'Call · 45m ago',
          dateTimeLabel: 'Today, 09:57 AM',
          statusLabel: 'Sent',
          isSuccess: true,
        ),
        RecentActivityItem(
          id: 'act-4',
          channel: AutomationChannelType.sms,
          eventType: 'Keyword Match Reply',
          maskedCustomerNumber: '+91 ••••• 6512',
          automationAction: 'SMS · 3h ago',
          dateTimeLabel: 'Today, 07:40 AM',
          statusLabel: 'Failed',
          isSuccess: false,
        ),
        RecentActivityItem(
          id: 'act-5',
          channel: AutomationChannelType.whatsapp,
          eventType: 'Order Confirmation',
          maskedCustomerNumber: '+91 ••••• 7740',
          automationAction: 'WhatsApp · Yesterday',
          dateTimeLabel: 'Yesterday, 06:15 PM',
          statusLabel: 'Delivered',
          isSuccess: true,
        ),
      ],
    );
  }
}

/// Live empty/zero-state dashboard repository used in the app when no dummy
/// data should be shown.
class LiveDashboardRepository implements DashboardRepository {
  const LiveDashboardRepository();

  @override
  Future<DashboardData?> fetchDashboard({
    required String userName,
    required String businessName,
    bool simulateEmpty = false,
    bool simulateError = false,
  }) async {
    if (simulateEmpty) return null;
    return DashboardData(
      userName: userName,
      businessName: businessName,
      overview: const DashboardOverviewStats(
        activeAutomations: 0,
        messagesSent: 0,
        successfulReplies: 0,
        failedAutomations: 0,
        remainingSmsQuota: 500,
        whatsappSent: 0,
      ),
      channels: const [
        ChannelSummary(
          channel: AutomationChannelType.sms,
          title: 'SMS Automation',
          description: 'Auto-replies to incoming SMS',
          statusLabel: 'Inactive',
          isActive: false,
          activeRulesCount: 0,
          actionLabel: 'Open SMS',
        ),
        ChannelSummary(
          channel: AutomationChannelType.whatsapp,
          title: 'WhatsApp Automation',
          description: 'WhatsApp Business Platform',
          statusLabel: 'Not Connected',
          isActive: false,
          activeRulesCount: 0,
          actionLabel: 'Open WhatsApp',
        ),
        ChannelSummary(
          channel: AutomationChannelType.call,
          title: 'Call Event Automation',
          description: 'Missed & rejected call replies',
          statusLabel: 'Inactive',
          isActive: false,
          activeRulesCount: 0,
          actionLabel: 'Open Calls',
        ),
      ],
      usage: const MonthlyUsageSummary(
        smsQuota: 500,
        smsUsed: 0,
        smsRemaining: 500,
        whatsappQuota: 0,
        whatsappUsed: 0,
        planName: 'Free / Local',
        renewalDateLabel: '—',
        monthlyBars: [],
      ),
      recentActivities: const [],
    );
  }
}

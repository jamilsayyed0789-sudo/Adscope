/// Channel identifier for Adsscope automation modules.
enum AutomationChannelType { sms, whatsapp, call }

/// Top-level overview counters for the dashboard.
class DashboardOverviewStats {
  const DashboardOverviewStats({
    required this.activeAutomations,
    required this.messagesSent,
    required this.successfulReplies,
    required this.failedAutomations,
    required this.remainingSmsQuota,
    required this.whatsappSent,
  });

  final int activeAutomations;
  final int messagesSent;
  final int successfulReplies;
  final int failedAutomations;
  final int remainingSmsQuota;
  final int whatsappSent;

  double get successRatePercent => messagesSent <= 0
      ? 0.0
      : ((successfulReplies / messagesSent) * 100).clamp(0.0, 100.0);
}

/// Summary card data for an automation channel (SMS, WhatsApp, or Call).
class ChannelSummary {
  const ChannelSummary({
    required this.channel,
    required this.title,
    required this.description,
    required this.statusLabel,
    required this.isActive,
    required this.activeRulesCount,
    required this.actionLabel,
  });

  final AutomationChannelType channel;
  final String title;
  final String description;
  final String statusLabel;
  final bool isActive;
  final int activeRulesCount;
  final String actionLabel;

  ChannelSummary copyWith({
    bool? isActive,
    String? statusLabel,
  }) {
    return ChannelSummary(
      channel: channel,
      title: title,
      description: description,
      statusLabel: statusLabel ?? this.statusLabel,
      isActive: isActive ?? this.isActive,
      activeRulesCount: activeRulesCount,
      actionLabel: actionLabel,
    );
  }
}

/// Single monthly bar in the 6-month replies mini-chart.
class MonthlyBarPoint {
  const MonthlyBarPoint({
    required this.monthLabel,
    required this.fraction,
    this.isCurrentMonth = false,
  });

  final String monthLabel;
  final double fraction;
  final bool isCurrentMonth;
}

/// Sample monthly quota and subscription summary.
class MonthlyUsageSummary {
  const MonthlyUsageSummary({
    required this.smsQuota,
    required this.smsUsed,
    required this.smsRemaining,
    required this.whatsappQuota,
    required this.whatsappUsed,
    required this.planName,
    required this.renewalDateLabel,
    required this.monthlyBars,
  });

  final int smsQuota;
  final int smsUsed;
  final int smsRemaining;
  final int whatsappQuota;
  final int whatsappUsed;
  final String planName;
  final String renewalDateLabel;
  final List<MonthlyBarPoint> monthlyBars;

  double get smsUsageProgress =>
      smsQuota <= 0 ? 0.0 : (smsUsed / smsQuota).clamp(0.0, 1.0);

  double get whatsappUsageProgress =>
      whatsappQuota <= 0 ? 0.0 : (whatsappUsed / whatsappQuota).clamp(0.0, 1.0);
}

/// Single recent automation execution entry.
class RecentActivityItem {
  const RecentActivityItem({
    required this.id,
    required this.channel,
    required this.eventType,
    required this.maskedCustomerNumber,
    required this.automationAction,
    required this.dateTimeLabel,
    required this.statusLabel,
    required this.isSuccess,
  });

  final String id;
  final AutomationChannelType channel;
  final String eventType;
  final String maskedCustomerNumber;
  final String automationAction;
  final String dateTimeLabel;
  final String statusLabel;
  final bool isSuccess;
}

/// Complete payload rendered by the main dashboard.
class DashboardData {
  const DashboardData({
    required this.userName,
    required this.businessName,
    required this.overview,
    required this.channels,
    required this.usage,
    required this.recentActivities,
  });

  final String userName;
  final String businessName;
  final DashboardOverviewStats overview;
  final List<ChannelSummary> channels;
  final MonthlyUsageSummary usage;
  final List<RecentActivityItem> recentActivities;

  DashboardData copyWith({
    List<ChannelSummary>? channels,
  }) {
    return DashboardData(
      userName: userName,
      businessName: businessName,
      overview: overview,
      channels: channels ?? this.channels,
      usage: usage,
      recentActivities: recentActivities,
    );
  }
}

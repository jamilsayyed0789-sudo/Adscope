/// Supported trigger types for SMS automation rules.
enum SmsTriggerType {
  incomingSms,
  keywordMatch,
  businessHours,
}

/// Keyword matching mode when [SmsTriggerType.keywordMatch] is selected.
enum SmsMatchCondition { contains, exactMatch }

/// Execution status for an SMS automation history entry.
enum SmsActivityStatus { successful, delivered, pending, failed }

/// Android SMS runtime/system permission categories.
enum SmsPermissionType {
  receiveSms,
  sendSms,
  readSms,
  readPhoneState,
  backgroundExecution,
}

/// Single SMS automation rule.
class SmsAutomationRule {
  const SmsAutomationRule({
    required this.id,
    required this.name,
    required this.description,
    required this.triggerType,
    required this.replyMessage,
    required this.isActive,
    this.repliesCount = 0,
    this.keyword = '',
    this.matchCondition = SmsMatchCondition.contains,
    this.caseSensitive = false,
    this.startTime = '10:00',
    this.endTime = '20:30',
  });

  final String id;
  final String name;
  final String description;
  final SmsTriggerType triggerType;
  final String replyMessage;
  final bool isActive;
  final int repliesCount;
  final String keyword;
  final SmsMatchCondition matchCondition;
  final bool caseSensitive;
  final String startTime;
  final String endTime;

  String get triggerLabel => switch (triggerType) {
        SmsTriggerType.incomingSms => 'Incoming SMS',
        SmsTriggerType.keywordMatch => 'Keyword Match',
        SmsTriggerType.businessHours => 'Business Hours',
      };

  SmsAutomationRule copyWith({
    String? name,
    String? description,
    SmsTriggerType? triggerType,
    String? replyMessage,
    bool? isActive,
    int? repliesCount,
    String? keyword,
    SmsMatchCondition? matchCondition,
    bool? caseSensitive,
    String? startTime,
    String? endTime,
  }) {
    return SmsAutomationRule(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      triggerType: triggerType ?? this.triggerType,
      replyMessage: replyMessage ?? this.replyMessage,
      isActive: isActive ?? this.isActive,
      repliesCount: repliesCount ?? this.repliesCount,
      keyword: keyword ?? this.keyword,
      matchCondition: matchCondition ?? this.matchCondition,
      caseSensitive: caseSensitive ?? this.caseSensitive,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
    );
  }
}

/// SMS automation execution log item.
class SmsActivityLog {
  const SmsActivityLog({
    required this.id,
    required this.ruleName,
    required this.maskedCustomerNumber,
    required this.receivedMessage,
    required this.automatedReply,
    required this.dateTimeLabel,
    required this.status,
    this.selectedSimLabel,
    this.failureReason,
  });

  final String id;
  final String ruleName;
  final String maskedCustomerNumber;
  final String receivedMessage;
  final String automatedReply;
  final String dateTimeLabel;
  final SmsActivityStatus status;
  final String? selectedSimLabel;
  final String? failureReason;
}

/// Summary metrics displayed on the SMS dashboard.
class SmsDashboardStats {
  const SmsDashboardStats({
    required this.smsSent,
    required this.monthlyLimit,
    required this.successfulReplies,
    required this.failedReplies,
  });

  final int smsSent;
  final int monthlyLimit;
  final int successfulReplies;
  final int failedReplies;

  int get remainingSms => (monthlyLimit - smsSent).clamp(0, monthlyLimit);
  double get usageProgress =>
      monthlyLimit <= 0 ? 0.0 : (smsSent / monthlyLimit).clamp(0.0, 1.0);
}

/// Active SIM card metadata detected on the Android device.
class SimCardInfo {
  const SimCardInfo({
    required this.subscriptionId,
    required this.slotIndex,
    required this.displayName,
    required this.carrierName,
    this.isActive = true,
  });

  final int subscriptionId;
  final int slotIndex;
  final String displayName;
  final String carrierName;
  final bool isActive;

  String get formattedLabel =>
      'SIM ${slotIndex + 1} · $carrierName ($displayName)';

  factory SimCardInfo.fromMap(Map<String, dynamic> map) {
    return SimCardInfo(
      subscriptionId: (map['subscriptionId'] as num?)?.toInt() ?? -1,
      slotIndex: (map['slotIndex'] as num?)?.toInt() ?? 0,
      displayName: map['displayName'] as String? ?? 'SIM',
      carrierName: map['carrierName'] as String? ?? 'Unknown Operator',
      isActive: map['isActive'] as bool? ?? true,
    );
  }
}

/// User-configured SIM-based SMS auto-reply settings and Adsscope limits.
class SmsAutoReplySettings {
  const SmsAutoReplySettings({
    this.autoReplyEnabled = false,
    this.defaultReply =
        'Thank you for contacting us. We will get back to you shortly.',
    this.selectedSimSubscriptionId,
    this.selectedSimLabel,
    this.dailyLimit = 100,
    this.monthlyLimit = 500,
    this.workingHoursStart = '00:00',
    this.workingHoursEnd = '23:59',
    this.activeDays = const [1, 2, 3, 4, 5, 6, 7],
  });

  static const String operatorAllowanceDisclaimer =
      'SMS charges and free SMS allowances depend on your mobile operator and recharge plan.';

  final bool autoReplyEnabled;
  final String defaultReply;
  final int? selectedSimSubscriptionId;
  final String? selectedSimLabel;
  final int dailyLimit;
  final int monthlyLimit;
  final String workingHoursStart;
  final String workingHoursEnd;
  final List<int> activeDays;

  SmsAutoReplySettings copyWith({
    bool? autoReplyEnabled,
    String? defaultReply,
    int? selectedSimSubscriptionId,
    bool clearSelectedSim = false,
    String? selectedSimLabel,
    int? dailyLimit,
    int? monthlyLimit,
    String? workingHoursStart,
    String? workingHoursEnd,
    List<int>? activeDays,
  }) {
    return SmsAutoReplySettings(
      autoReplyEnabled: autoReplyEnabled ?? this.autoReplyEnabled,
      defaultReply: defaultReply ?? this.defaultReply,
      selectedSimSubscriptionId: clearSelectedSim
          ? null
          : (selectedSimSubscriptionId ?? this.selectedSimSubscriptionId),
      selectedSimLabel: clearSelectedSim
          ? null
          : (selectedSimLabel ?? this.selectedSimLabel),
      dailyLimit: dailyLimit ?? this.dailyLimit,
      monthlyLimit: monthlyLimit ?? this.monthlyLimit,
      workingHoursStart: workingHoursStart ?? this.workingHoursStart,
      workingHoursEnd: workingHoursEnd ?? this.workingHoursEnd,
      activeDays: activeDays ?? this.activeDays,
    );
  }
}

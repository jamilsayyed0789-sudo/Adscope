/// Supported Android call event types (subject to OS & OEM support).
enum CallEventType {
  incomingCall,
  missedCall,
  rejectedCall,
  outgoingCall,
  unansweredCall,
}

/// Response action channel triggered by a call event.
enum CallResponseChannel {
  smsReply,
  whatsappTemplate,
}

/// Execution status for a call automation history entry.
enum CallHistoryStatus { successful, failed, skipped }

/// Android permission categories for call automation.
enum CallPermissionType {
  phoneState,
  callLog,
  smsSending,
  contacts,
  notifications,
  backgroundExecution,
}

/// Single call automation rule.
class CallAutomationRule {
  const CallAutomationRule({
    required this.id,
    required this.name,
    required this.eventType,
    required this.responseChannel,
    required this.responseMessage,
    required this.isActive,
    this.delaySeconds = 5,
    this.onlyUnknownNumbers = false,
    this.businessHoursOnly = false,
    this.triggersCount = 0,
  });

  final String id;
  final String name;
  final CallEventType eventType;
  final CallResponseChannel responseChannel;
  final String responseMessage;
  final bool isActive;
  final int delaySeconds;
  final bool onlyUnknownNumbers;
  final bool businessHoursOnly;
  final int triggersCount;

  String get eventLabel => switch (eventType) {
        CallEventType.incomingCall => 'Incoming Call',
        CallEventType.missedCall => 'Missed Call',
        CallEventType.rejectedCall => 'Rejected Call',
        CallEventType.outgoingCall => 'Outgoing Call',
        CallEventType.unansweredCall => 'Unanswered Call',
      };

  String get channelLabel => switch (responseChannel) {
        CallResponseChannel.smsReply => 'SMS Auto-Reply',
        CallResponseChannel.whatsappTemplate => 'WhatsApp (Template/Eligible)',
      };

  CallAutomationRule copyWith({
    String? name,
    CallEventType? eventType,
    CallResponseChannel? responseChannel,
    String? responseMessage,
    bool? isActive,
    int? delaySeconds,
    bool? onlyUnknownNumbers,
    bool? businessHoursOnly,
    int? triggersCount,
  }) {
    return CallAutomationRule(
      id: id,
      name: name ?? this.name,
      eventType: eventType ?? this.eventType,
      responseChannel: responseChannel ?? this.responseChannel,
      responseMessage: responseMessage ?? this.responseMessage,
      isActive: isActive ?? this.isActive,
      delaySeconds: delaySeconds ?? this.delaySeconds,
      onlyUnknownNumbers: onlyUnknownNumbers ?? this.onlyUnknownNumbers,
      businessHoursOnly: businessHoursOnly ?? this.businessHoursOnly,
      triggersCount: triggersCount ?? this.triggersCount,
    );
  }
}

/// Call automation execution log entry.
class CallEventLog {
  const CallEventLog({
    required this.id,
    required this.maskedNumber,
    required this.eventType,
    required this.dateTimeLabel,
    required this.responseAction,
    required this.status,
    this.failureReason,
  });

  final String id;
  final String maskedNumber;
  final CallEventType eventType;
  final String dateTimeLabel;
  final String responseAction;
  final CallHistoryStatus status;
  final String? failureReason;

  String get eventLabel => switch (eventType) {
        CallEventType.incomingCall => 'Incoming Call',
        CallEventType.missedCall => 'Missed Call',
        CallEventType.rejectedCall => 'Rejected Call',
        CallEventType.outgoingCall => 'Outgoing Call',
        CallEventType.unansweredCall => 'Unanswered Call',
      };
}

/// Summary metrics for Call Automation dashboard.
class CallDashboardStats {
  const CallDashboardStats({
    required this.totalCallEvents,
    required this.successfulActions,
    required this.failedActions,
  });

  final int totalCallEvents;
  final int successfulActions;
  final int failedActions;
}

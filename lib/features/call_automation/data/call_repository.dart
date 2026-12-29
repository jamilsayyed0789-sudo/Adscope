import '../domain/call_models.dart';

/// Contract for call automation rules, stats, and event history.
abstract interface class CallRepository {
  Future<CallDashboardStats> fetchStats();
  Future<List<CallAutomationRule>> fetchRules();
  Future<List<CallEventLog>> fetchEventHistory();
  Future<CallAutomationRule> saveRule(CallAutomationRule rule);
  Future<void> toggleRule(String id, bool isActive);
  Future<void> deleteRule(String id);
  Future<void> logCallEvent(
    CallEventLog log, {
    String? automationId,
    DateTime? occurredAt,
  });
}

/// Structured sample data repository matching Stitch 5.1–5.8.
class SampleCallRepository implements CallRepository {
  @override
  Future<CallDashboardStats> fetchStats() async {
    return const CallDashboardStats(
      totalCallEvents: 1250,
      successfulActions: 840,
      failedActions: 8,
    );
  }

  @override
  Future<List<CallAutomationRule>> fetchRules() async {
    return const [
      CallAutomationRule(
        id: 'call-1',
        name: 'Missed Customer Call',
        eventType: CallEventType.missedCall,
        responseChannel: CallResponseChannel.smsReply,
        responseMessage:
            'Sorry we missed your call at Sharma Electronics! Reply here or visit us 10 AM – 8:30 PM.',
        isActive: true,
        delaySeconds: 10,
        triggersCount: 492,
      ),
      CallAutomationRule(
        id: 'call-2',
        name: 'Rejected Call Follow-up',
        eventType: CallEventType.rejectedCall,
        responseChannel: CallResponseChannel.smsReply,
        responseMessage:
            'Currently on another line—we will call you back shortly.',
        isActive: true,
        delaySeconds: 5,
        triggersCount: 218,
      ),
      CallAutomationRule(
        id: 'call-3',
        name: 'After Business Hours',
        eventType: CallEventType.unansweredCall,
        responseChannel: CallResponseChannel.whatsappTemplate,
        responseMessage:
            'Thanks for calling! Our store is closed right now. Use approved template follow-up.',
        isActive: false,
        businessHoursOnly: true,
        triggersCount: 130,
      ),
    ];
  }

  @override
  Future<List<CallEventLog>> fetchEventHistory() async {
    return const [
      CallEventLog(
        id: 'clog-1',
        maskedNumber: '+91 98112 •••19',
        eventType: CallEventType.missedCall,
        dateTimeLabel: 'Today, 10:35 AM',
        responseAction: 'SMS Auto-Reply',
        status: CallHistoryStatus.successful,
      ),
      CallEventLog(
        id: 'clog-2',
        maskedNumber: '+91 99201 •••44',
        eventType: CallEventType.rejectedCall,
        dateTimeLabel: 'Today, 9:48 AM',
        responseAction: 'SMS Auto-Reply',
        status: CallHistoryStatus.successful,
      ),
      CallEventLog(
        id: 'clog-3',
        maskedNumber: '+91 97654 •••08',
        eventType: CallEventType.unansweredCall,
        dateTimeLabel: 'Yesterday, 8:50 PM',
        responseAction: 'WhatsApp Template',
        status: CallHistoryStatus.failed,
        failureReason: 'WhatsApp template eligibility / opt-in not confirmed.',
      ),
    ];
  }

  @override
  Future<CallAutomationRule> saveRule(CallAutomationRule rule) async => rule;

  @override
  Future<void> toggleRule(String id, bool isActive) async {}

  @override
  Future<void> deleteRule(String id) async {}

  @override
  Future<void> logCallEvent(
    CallEventLog log, {
    String? automationId,
    DateTime? occurredAt,
  }) async {}
}

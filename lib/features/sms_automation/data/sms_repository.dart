import '../domain/sms_models.dart';

/// Contract for SMS automation rules, metrics, and execution history.
abstract interface class SmsRepository {
  Future<SmsDashboardStats> fetchStats();
  Future<List<SmsAutomationRule>> fetchRules();
  Future<List<SmsActivityLog>> fetchActivityLogs();
  Future<SmsAutomationRule> saveRule(SmsAutomationRule rule);
  Future<void> toggleRule(String id, bool isActive);
  Future<void> deleteRule(String id);
  Future<void> logExecution(
    SmsActivityLog log, {
    String? automationId,
    String direction = 'outbound',
    String? failureReason,
  });
  Future<SmsAutoReplySettings> fetchAutoReplySettings();
  Future<SmsAutoReplySettings> saveAutoReplySettings(
    SmsAutoReplySettings settings,
    List<SmsAutomationRule> rules,
  );
}

/// Structured sample data repository matching Stitch 3.1–3.8.
class SampleSmsRepository implements SmsRepository {
  @override
  Future<SmsDashboardStats> fetchStats() async {
    return const SmsDashboardStats(
      smsSent: 180,
      monthlyLimit: 500,
      successfulReplies: 165,
      failedReplies: 3,
    );
  }

  @override
  Future<List<SmsAutomationRule>> fetchRules() async {
    return const [
      SmsAutomationRule(
        id: 'sms-1',
        name: 'Customer Welcome',
        description: 'Greet first-time SMS inquiries automatically',
        triggerType: SmsTriggerType.incomingSms,
        replyMessage:
            'Thanks for messaging Sharma Electronics! Our store is open 10 AM – 8:30 PM. We will reply shortly.',
        isActive: true,
        repliesCount: 118,
      ),
      SmsAutomationRule(
        id: 'sms-2',
        name: 'Price Inquiry Auto-Reply',
        description: 'Send catalog link when customer texts PRICE or RATE',
        triggerType: SmsTriggerType.keywordMatch,
        keyword: 'PRICE',
        matchCondition: SmsMatchCondition.contains,
        replyMessage:
            'Hi! Check our latest product price list at https://sharmaelectronics.in/catalog or call +91 98204 51230.',
        isActive: true,
        repliesCount: 47,
      ),
      SmsAutomationRule(
        id: 'sms-3',
        name: 'Business Hours Reply',
        description: 'Respond during store operating hours',
        triggerType: SmsTriggerType.businessHours,
        startTime: '10:00',
        endTime: '20:30',
        replyMessage:
            'We are currently open (10:00 AM – 8:30 PM). Our team will assist you shortly.',
        isActive: false,
        repliesCount: 15,
      ),
    ];
  }

  @override
  Future<List<SmsActivityLog>> fetchActivityLogs() async {
    return const [
      SmsActivityLog(
        id: 'log-1',
        ruleName: 'Customer Welcome',
        maskedCustomerNumber: '+91 98112 •••19',
        receivedMessage: 'Hi, are you open today?',
        automatedReply:
            'Thanks for messaging Sharma Electronics! Our store is open 10 AM – 8:30 PM.',
        dateTimeLabel: 'Today, 10:18 AM',
        status: SmsActivityStatus.successful,
      ),
      SmsActivityLog(
        id: 'log-2',
        ruleName: 'Price Inquiry Auto-Reply',
        maskedCustomerNumber: '+91 99201 •••44',
        receivedMessage: 'Please share PRICE for LED TV 43 inch',
        automatedReply:
            'Hi! Check our latest product price list at https://sharmaelectronics.in/catalog.',
        dateTimeLabel: 'Today, 9:55 AM',
        status: SmsActivityStatus.pending,
      ),
      SmsActivityLog(
        id: 'log-3',
        ruleName: 'Business Hours Reply',
        maskedCustomerNumber: '+91 97654 •••08',
        receivedMessage: 'Store location please?',
        automatedReply: 'Carrier delivery timeout · Tap to retry',
        dateTimeLabel: 'Yesterday, 8:40 PM',
        status: SmsActivityStatus.failed,
      ),
    ];
  }

  @override
  Future<SmsAutomationRule> saveRule(SmsAutomationRule rule) async => rule;

  @override
  Future<void> toggleRule(String id, bool isActive) async {}

  @override
  Future<void> deleteRule(String id) async {}

  @override
  Future<void> logExecution(
    SmsActivityLog log, {
    String? automationId,
    String direction = 'outbound',
    String? failureReason,
  }) async {}

  SmsAutoReplySettings _settings = const SmsAutoReplySettings();

  @override
  Future<SmsAutoReplySettings> fetchAutoReplySettings() async => _settings;

  @override
  Future<SmsAutoReplySettings> saveAutoReplySettings(
    SmsAutoReplySettings settings,
    List<SmsAutomationRule> rules,
  ) async {
    _settings = settings;
    return _settings;
  }
}

import '../domain/unified_automation_models.dart';

/// Contract for unified cross-channel automation management.
abstract interface class UnifiedAutomationRepository {
  Future<List<UnifiedAutomationRule>> fetchAllRules();
}

/// Structured sample rules across SMS, WhatsApp, and Call channels.
class SampleUnifiedAutomationRepository implements UnifiedAutomationRepository {
  @override
  Future<List<UnifiedAutomationRule>> fetchAllRules() async {
    return const [
      UnifiedAutomationRule(
        id: 'uni-1',
        name: 'Customer Welcome',
        channel: UnifiedChannel.sms,
        triggerType: 'Incoming SMS',
        triggerConditions: 'Any incoming customer SMS',
        configuredResponse:
            'Thanks for messaging Sharma Electronics! Our store is open 10 AM – 8:30 PM.',
        status: UnifiedRuleStatus.active,
        createdDateLabel: 'Nov 12, 2026',
        lastExecutionLabel: 'Today, 10:30 AM',
        totalExecutions: 1120,
        successExecutions: 1112,
        failedExecutions: 8,
      ),
      UnifiedAutomationRule(
        id: 'uni-2',
        name: 'WhatsApp Welcome Message',
        channel: UnifiedChannel.whatsapp,
        triggerType: 'Incoming Message',
        triggerConditions: '24h customer service window',
        configuredResponse:
            'Namaste! Welcome to Sharma Electronics. Reply with PRICE or SUPPORT.',
        status: UnifiedRuleStatus.active,
        createdDateLabel: 'Nov 18, 2026',
        lastExecutionLabel: 'Today, 10:15 AM',
        totalExecutions: 840,
        successExecutions: 836,
        failedExecutions: 4,
      ),
      UnifiedAutomationRule(
        id: 'uni-3',
        name: 'Missed Call Follow-up',
        channel: UnifiedChannel.call,
        triggerType: 'Missed Call',
        triggerConditions: 'After 10s delay · All callers',
        configuredResponse:
            'Sorry we missed your call at Sharma Electronics! We will call back shortly.',
        status: UnifiedRuleStatus.active,
        createdDateLabel: 'Nov 25, 2026',
        lastExecutionLabel: 'Today, 9:50 AM',
        totalExecutions: 492,
        successExecutions: 486,
        failedExecutions: 6,
      ),
      UnifiedAutomationRule(
        id: 'uni-4',
        name: 'Business Closed Reply',
        channel: UnifiedChannel.whatsapp,
        triggerType: 'Business Hours',
        triggerConditions: '8:30 PM – 10:00 AM',
        configuredResponse:
            'We are currently closed. Store hours are 10:00 AM – 8:30 PM.',
        status: UnifiedRuleStatus.inactive,
        createdDateLabel: 'Dec 01, 2026',
        lastExecutionLabel: 'Yesterday, 9:15 PM',
        totalExecutions: 185,
        successExecutions: 185,
        failedExecutions: 0,
      ),
      UnifiedAutomationRule(
        id: 'uni-5',
        name: 'Promo Template Broadcast',
        channel: UnifiedChannel.whatsapp,
        triggerType: 'Keyword Match',
        triggerConditions: 'Keyword: OFFER (Rejected template)',
        configuredResponse: 'flash_sale_alert template',
        status: UnifiedRuleStatus.failed,
        createdDateLabel: 'Dec 10, 2026',
        lastExecutionLabel: 'Yesterday, 7:15 PM',
        totalExecutions: 24,
        successExecutions: 12,
        failedExecutions: 12,
      ),
    ];
  }
}

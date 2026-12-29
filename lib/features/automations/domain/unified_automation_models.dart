/// Channel category for unified automation management.
enum UnifiedChannel { sms, whatsapp, call }

/// Lifecycle status of a unified automation rule.
enum UnifiedRuleStatus { active, inactive, failed }

/// Shared automation rule model used by All Automations & Automation Details.
class UnifiedAutomationRule {
  const UnifiedAutomationRule({
    required this.id,
    required this.name,
    required this.channel,
    required this.triggerType,
    required this.triggerConditions,
    required this.configuredResponse,
    required this.status,
    required this.createdDateLabel,
    required this.lastExecutionLabel,
    required this.totalExecutions,
    required this.successExecutions,
    required this.failedExecutions,
  });

  final String id;
  final String name;
  final UnifiedChannel channel;
  final String triggerType;
  final String triggerConditions;
  final String configuredResponse;
  final UnifiedRuleStatus status;
  final String createdDateLabel;
  final String lastExecutionLabel;
  final int totalExecutions;
  final int successExecutions;
  final int failedExecutions;

  bool get isActive => status == UnifiedRuleStatus.active;

  String get channelLabel => switch (channel) {
        UnifiedChannel.sms => 'SMS',
        UnifiedChannel.whatsapp => 'WhatsApp',
        UnifiedChannel.call => 'Calls',
      };

  UnifiedAutomationRule copyWith({
    UnifiedRuleStatus? status,
  }) {
    return UnifiedAutomationRule(
      id: id,
      name: name,
      channel: channel,
      triggerType: triggerType,
      triggerConditions: triggerConditions,
      configuredResponse: configuredResponse,
      status: status ?? this.status,
      createdDateLabel: createdDateLabel,
      lastExecutionLabel: lastExecutionLabel,
      totalExecutions: totalExecutions,
      successExecutions: successExecutions,
      failedExecutions: failedExecutions,
    );
  }
}

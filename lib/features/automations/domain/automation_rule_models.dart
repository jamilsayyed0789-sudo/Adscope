import 'unified_automation_models.dart';

/// Supported automation channels matching `automations.automation_type`.
enum AutomationChannel {
  sms('SMS'),
  whatsapp('WhatsApp'),
  call('Call');

  const AutomationChannel(this.dbValue);
  final String dbValue;

  UnifiedChannel get toUnified => switch (this) {
        AutomationChannel.sms => UnifiedChannel.sms,
        AutomationChannel.whatsapp => UnifiedChannel.whatsapp,
        AutomationChannel.call => UnifiedChannel.call,
      };

  static AutomationChannel fromDb(String raw) {
    return switch (raw.trim().toLowerCase()) {
      'sms' => AutomationChannel.sms,
      'whatsapp' => AutomationChannel.whatsapp,
      'call' => AutomationChannel.call,
      _ => throw ArgumentError('Unsupported automation_type: $raw'),
    };
  }
}

/// Supported trigger events strictly scoped per channel.
enum AutomationTriggerType {
  incomingSms(
    dbValue: 'incoming_sms',
    label: 'Incoming SMS',
    channel: AutomationChannel.sms,
    platformNotice:
        'Requires Android SMS permissions and Google Play policy compliance.',
  ),
  incomingWhatsappMessage(
    dbValue: 'incoming_whatsapp_message',
    label: 'Incoming WhatsApp Message',
    channel: AutomationChannel.whatsapp,
    platformNotice:
        'Requires official Meta WhatsApp Business Platform webhook & 24h window.',
  ),
  whatsappStatusWebhook(
    dbValue: 'whatsapp_status_webhook',
    label: 'Supported Webhook Event',
    channel: AutomationChannel.whatsapp,
    platformNotice:
        'Triggered only by verified Meta Cloud API webhook events.',
  ),
  incomingCall(
    dbValue: 'incoming_call',
    label: 'Incoming Call',
    channel: AutomationChannel.call,
    platformNotice:
        'Requires Android READ_PHONE_STATE (and READ_CALL_LOG for caller number).',
  ),
  missedCall(
    dbValue: 'missed_call',
    label: 'Missed Call',
    channel: AutomationChannel.call,
    platformNotice:
        'Detected via Android call state transition; subject to OEM background limits.',
  ),
  rejectedCall(
    dbValue: 'rejected_call',
    label: 'Rejected Call',
    channel: AutomationChannel.call,
    platformNotice:
        'Distinguishing rejected vs missed calls may require Default Dialer role on Android.',
  ),
  outgoingCall(
    dbValue: 'outgoing_call',
    label: 'Outgoing Call',
    channel: AutomationChannel.call,
    platformNotice:
        'Requires Android call-state permissions and OS support.',
  );

  const AutomationTriggerType({
    required this.dbValue,
    required this.label,
    required this.channel,
    required this.platformNotice,
  });

  final String dbValue;
  final String label;
  final AutomationChannel channel;
  final String platformNotice;

  static List<AutomationTriggerType> forChannel(AutomationChannel channel) =>
      values.where((t) => t.channel == channel).toList(growable: false);

  static AutomationTriggerType? tryFromDb(String raw) {
    for (final t in values) {
      if (t.dbValue == raw) return t;
    }
    return null;
  }
}

/// Supported response types stored in `automation_rules.response_type`.
enum AutomationResponseType {
  textReply('text_reply', 'Text Auto-Reply'),
  smsAutoReply('sms_auto_reply', 'SMS Auto-Reply'),
  whatsappTemplate('whatsapp_template', 'WhatsApp Approved Template');

  const AutomationResponseType(this.dbValue, this.label);
  final String dbValue;
  final String label;

  static AutomationResponseType fromDb(String raw) {
    return values.firstWhere(
      (e) => e.dbValue == raw,
      orElse: () => AutomationResponseType.textReply,
    );
  }
}

/// Structured rule record matching `public.automation_rules`.
class AutomationRuleRecord {
  const AutomationRuleRecord({
    required this.id,
    required this.automationId,
    required this.triggerType,
    required this.conditions,
    required this.responseType,
    required this.responseContent,
    this.scheduleSettings,
    this.isEnabled = true,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String automationId;
  final AutomationTriggerType triggerType;
  final Map<String, dynamic> conditions;
  final AutomationResponseType responseType;
  final String responseContent;
  final Map<String, dynamic>? scheduleSettings;
  final bool isEnabled;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get conditionSummary {
    final mode = conditions['match_mode'] as String? ?? 'any';
    if (mode == 'keyword') {
      final keywords = (conditions['keywords'] as List?)?.cast<String>() ?? [];
      return keywords.isEmpty
          ? 'Keyword match'
          : 'Keywords: ${keywords.join(', ')}';
    }
    return 'All matching ${triggerType.label.toLowerCase()} events';
  }

  AutomationRuleRecord copyWith({
    String? id,
    String? automationId,
    AutomationTriggerType? triggerType,
    Map<String, dynamic>? conditions,
    AutomationResponseType? responseType,
    String? responseContent,
    Map<String, dynamic>? scheduleSettings,
    bool? isEnabled,
  }) {
    return AutomationRuleRecord(
      id: id ?? this.id,
      automationId: automationId ?? this.automationId,
      triggerType: triggerType ?? this.triggerType,
      conditions: conditions ?? this.conditions,
      responseType: responseType ?? this.responseType,
      responseContent: responseContent ?? this.responseContent,
      scheduleSettings: scheduleSettings ?? this.scheduleSettings,
      isEnabled: isEnabled ?? this.isEnabled,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  factory AutomationRuleRecord.fromJson(Map<String, dynamic> json) {
    final triggerRaw = json['trigger_type'] as String? ?? '';
    final trigger = AutomationTriggerType.tryFromDb(triggerRaw);
    if (trigger == null) {
      throw ArgumentError('Unsupported trigger_type: $triggerRaw');
    }
    return AutomationRuleRecord(
      id: json['id'] as String,
      automationId: json['automation_id'] as String,
      triggerType: trigger,
      conditions: Map<String, dynamic>.from(
        (json['conditions'] as Map?) ?? const {},
      ),
      responseType: AutomationResponseType.fromDb(
        json['response_type'] as String? ?? 'text_reply',
      ),
      responseContent: json['response_content'] as String? ?? '',
      scheduleSettings: json['schedule_settings'] is Map
          ? Map<String, dynamic>.from(json['schedule_settings'] as Map)
          : null,
      isEnabled: json['is_enabled'] as bool? ?? true,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
      updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? ''),
    );
  }

  Map<String, dynamic> toInsertJson(String parentAutomationId) => {
        'automation_id': parentAutomationId,
        'trigger_type': triggerType.dbValue,
        'conditions': conditions,
        'response_type': responseType.dbValue,
        'response_content': responseContent.trim(),
        'schedule_settings': scheduleSettings,
        'is_enabled': isEnabled,
      };
}

/// Top-level automation record matching `public.automations` + its rules.
class AutomationRecord {
  const AutomationRecord({
    required this.id,
    required this.userId,
    required this.businessId,
    required this.automationName,
    required this.automationType,
    this.description = '',
    this.isEnabled = true,
    this.totalExecutions = 0,
    this.successExecutions = 0,
    this.failedExecutions = 0,
    this.lastExecutedAt,
    this.createdAt,
    this.updatedAt,
    this.rules = const [],
  });

  final String id;
  final String userId;
  final String businessId;
  final String automationName;
  final AutomationChannel automationType;
  final String description;
  final bool isEnabled;
  final int totalExecutions;
  final int successExecutions;
  final int failedExecutions;
  final DateTime? lastExecutedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<AutomationRuleRecord> rules;

  AutomationRecord copyWith({
    String? automationName,
    AutomationChannel? automationType,
    String? description,
    bool? isEnabled,
    List<AutomationRuleRecord>? rules,
  }) {
    return AutomationRecord(
      id: id,
      userId: userId,
      businessId: businessId,
      automationName: automationName ?? this.automationName,
      automationType: automationType ?? this.automationType,
      description: description ?? this.description,
      isEnabled: isEnabled ?? this.isEnabled,
      totalExecutions: totalExecutions,
      successExecutions: successExecutions,
      failedExecutions: failedExecutions,
      lastExecutedAt: lastExecutedAt,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
      rules: rules ?? this.rules,
    );
  }

  UnifiedAutomationRule toUnified() {
    final primaryRule = rules.isNotEmpty ? rules.first : null;
    final createdLabel = createdAt == null
        ? 'Just now'
        : '${createdAt!.day.toString().padLeft(2, '0')}/${createdAt!.month.toString().padLeft(2, '0')}/${createdAt!.year}';
    final lastLabel = lastExecutedAt == null
        ? 'Not executed yet'
        : '${lastExecutedAt!.day.toString().padLeft(2, '0')}/${lastExecutedAt!.month.toString().padLeft(2, '0')}';

    return UnifiedAutomationRule(
      id: id,
      name: automationName,
      channel: automationType.toUnified,
      triggerType: primaryRule?.triggerType.label ?? automationType.dbValue,
      triggerConditions: primaryRule?.conditionSummary ?? 'No rule attached',
      configuredResponse: primaryRule?.responseContent ?? '',
      status: isEnabled
          ? UnifiedRuleStatus.active
          : UnifiedRuleStatus.inactive,
      createdDateLabel: createdLabel,
      lastExecutionLabel: lastLabel,
      totalExecutions: totalExecutions,
      successExecutions: successExecutions,
      failedExecutions: failedExecutions,
    );
  }

  factory AutomationRecord.fromJson(Map<String, dynamic> json) {
    final rawRules = (json['automation_rules'] as List?) ?? const [];
    return AutomationRecord(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      businessId: json['business_id'] as String,
      automationName: json['automation_name'] as String,
      automationType:
          AutomationChannel.fromDb(json['automation_type'] as String),
      description: (json['description'] as String?) ?? '',
      isEnabled: json['is_enabled'] as bool? ?? true,
      totalExecutions: json['total_executions'] as int? ?? 0,
      successExecutions: json['success_executions'] as int? ?? 0,
      failedExecutions: json['failed_executions'] as int? ?? 0,
      lastExecutedAt:
          DateTime.tryParse(json['last_executed_at'] as String? ?? ''),
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
      updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? ''),
      rules: rawRules
          .whereType<Map<String, dynamic>>()
          .map(AutomationRuleRecord.fromJson)
          .toList(),
    );
  }
}

/// Validation result for automation & rule creation/updates.
class RuleValidationResult {
  const RuleValidationResult({required this.errors});

  final List<String> errors;
  bool get isValid => errors.isEmpty;
  String? get firstError => errors.isEmpty ? null : errors.first;
}

/// Validates structured automation rules before persistence or evaluation.
abstract final class RuleValidator {
  static RuleValidationResult validate({
    required String automationName,
    required AutomationChannel channel,
    required AutomationTriggerType triggerType,
    required Map<String, dynamic> conditions,
    required String responseContent,
  }) {
    final errors = <String>[];

    if (automationName.trim().length < 2) {
      errors.add('Automation name must be at least 2 characters.');
    }
    if (triggerType.channel != channel) {
      errors.add(
        'Trigger "${triggerType.label}" does not belong to channel ${channel.dbValue}.',
      );
    }
    if (responseContent.trim().isEmpty) {
      errors.add('Response content is required.');
    }

    final matchMode = conditions['match_mode'] as String? ?? 'any';
    if (matchMode == 'keyword') {
      final keywords = (conditions['keywords'] as List?)
              ?.whereType<String>()
              .map((k) => k.trim())
              .where((k) => k.isNotEmpty)
              .toList() ??
          const [];
      if (keywords.isEmpty) {
        errors.add('At least one keyword is required for keyword matching.');
      }
    }

    return RuleValidationResult(errors: errors);
  }

  /// Disabled automations or disabled rules must never execute.
  static bool canExecute(
    AutomationRecord automation,
    AutomationRuleRecord rule,
  ) {
    if (!automation.isEnabled || !rule.isEnabled) return false;
    return validate(
      automationName: automation.automationName,
      channel: automation.automationType,
      triggerType: rule.triggerType,
      conditions: rule.conditions,
      responseContent: rule.responseContent,
    ).isValid;
  }
}

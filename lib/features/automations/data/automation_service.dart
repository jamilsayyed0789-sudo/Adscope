import '../domain/automation_rule_models.dart';

/// Exception thrown by automation CRUD or rule validation operations.
class AutomationServiceException implements Exception {
  const AutomationServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Service contract for Automation & Rule CRUD operations.
abstract interface class AutomationService {
  Future<List<AutomationRecord>> fetchAutomations();

  Future<AutomationRecord> createAutomation({
    required String automationName,
    required AutomationChannel channel,
    required String description,
    required bool isEnabled,
    required AutomationTriggerType triggerType,
    required Map<String, dynamic> conditions,
    required AutomationResponseType responseType,
    required String responseContent,
    Map<String, dynamic>? scheduleSettings,
  });

  Future<AutomationRecord> updateAutomation({
    required String automationId,
    required String automationName,
    required AutomationChannel channel,
    required String description,
    required bool isEnabled,
    required AutomationTriggerType triggerType,
    required Map<String, dynamic> conditions,
    required AutomationResponseType responseType,
    required String responseContent,
    Map<String, dynamic>? scheduleSettings,
  });

  Future<void> toggleAutomation(String automationId, bool enabled);

  Future<void> deleteAutomation(String automationId);

  Future<AutomationRuleRecord> addRule({
    required String automationId,
    required AutomationChannel channel,
    required AutomationTriggerType triggerType,
    required Map<String, dynamic> conditions,
    required AutomationResponseType responseType,
    required String responseContent,
    Map<String, dynamic>? scheduleSettings,
    bool isEnabled = true,
  });
}

/// In-memory [AutomationService] used in unit/widget tests without Supabase.
class LocalAutomationService implements AutomationService {
  LocalAutomationService({this.userId = 'demo-user'}) : _items = [];

  final String userId;
  final List<AutomationRecord> _items;
  int _counter = 1;

  @override
  Future<List<AutomationRecord>> fetchAutomations() async =>
      List.unmodifiable(_items);

  @override
  Future<AutomationRecord> createAutomation({
    required String automationName,
    required AutomationChannel channel,
    required String description,
    required bool isEnabled,
    required AutomationTriggerType triggerType,
    required Map<String, dynamic> conditions,
    required AutomationResponseType responseType,
    required String responseContent,
    Map<String, dynamic>? scheduleSettings,
  }) async {
    final validation = RuleValidator.validate(
      automationName: automationName,
      channel: channel,
      triggerType: triggerType,
      conditions: conditions,
      responseContent: responseContent,
    );
    if (!validation.isValid) {
      throw AutomationServiceException(validation.firstError!);
    }

    final autoId = 'auto-${_counter++}';
    final ruleId = 'rule-${_counter++}';
    final now = DateTime.now();
    final record = AutomationRecord(
      id: autoId,
      userId: userId,
      businessId: 'demo-biz',
      automationName: automationName.trim(),
      automationType: channel,
      description: description.trim(),
      isEnabled: isEnabled,
      createdAt: now,
      updatedAt: now,
      rules: [
        AutomationRuleRecord(
          id: ruleId,
          automationId: autoId,
          triggerType: triggerType,
          conditions: conditions,
          responseType: responseType,
          responseContent: responseContent.trim(),
          scheduleSettings: scheduleSettings,
          isEnabled: isEnabled,
          createdAt: now,
          updatedAt: now,
        ),
      ],
    );
    _items.insert(0, record);
    return record;
  }

  @override
  Future<AutomationRecord> updateAutomation({
    required String automationId,
    required String automationName,
    required AutomationChannel channel,
    required String description,
    required bool isEnabled,
    required AutomationTriggerType triggerType,
    required Map<String, dynamic> conditions,
    required AutomationResponseType responseType,
    required String responseContent,
    Map<String, dynamic>? scheduleSettings,
  }) async {
    final validation = RuleValidator.validate(
      automationName: automationName,
      channel: channel,
      triggerType: triggerType,
      conditions: conditions,
      responseContent: responseContent,
    );
    if (!validation.isValid) {
      throw AutomationServiceException(validation.firstError!);
    }

    final idx = _items.indexWhere((a) => a.id == automationId);
    if (idx == -1) {
      throw const AutomationServiceException('Automation not found.');
    }
    final existing = _items[idx];
    final updatedRule = (existing.rules.isNotEmpty
            ? existing.rules.first
            : AutomationRuleRecord(
                id: 'rule-${_counter++}',
                automationId: automationId,
                triggerType: triggerType,
                conditions: conditions,
                responseType: responseType,
                responseContent: responseContent.trim(),
              ))
        .copyWith(
      triggerType: triggerType,
      conditions: conditions,
      responseType: responseType,
      responseContent: responseContent.trim(),
      scheduleSettings: scheduleSettings,
      isEnabled: isEnabled,
    );
    final updated = existing.copyWith(
      automationName: automationName.trim(),
      automationType: channel,
      description: description.trim(),
      isEnabled: isEnabled,
      rules: [updatedRule, ...existing.rules.skip(1)],
    );
    _items[idx] = updated;
    return updated;
  }

  @override
  Future<void> toggleAutomation(String automationId, bool enabled) async {
    final idx = _items.indexWhere((a) => a.id == automationId);
    if (idx == -1) return;
    _items[idx] = _items[idx].copyWith(isEnabled: enabled);
  }

  @override
  Future<void> deleteAutomation(String automationId) async {
    _items.removeWhere((a) => a.id == automationId);
  }

  @override
  Future<AutomationRuleRecord> addRule({
    required String automationId,
    required AutomationChannel channel,
    required AutomationTriggerType triggerType,
    required Map<String, dynamic> conditions,
    required AutomationResponseType responseType,
    required String responseContent,
    Map<String, dynamic>? scheduleSettings,
    bool isEnabled = true,
  }) async {
    final idx = _items.indexWhere((a) => a.id == automationId);
    if (idx == -1) {
      throw const AutomationServiceException('Parent automation not found.');
    }
    final validation = RuleValidator.validate(
      automationName: _items[idx].automationName,
      channel: channel,
      triggerType: triggerType,
      conditions: conditions,
      responseContent: responseContent,
    );
    if (!validation.isValid) {
      throw AutomationServiceException(validation.firstError!);
    }
    final rule = AutomationRuleRecord(
      id: 'rule-${_counter++}',
      automationId: automationId,
      triggerType: triggerType,
      conditions: conditions,
      responseType: responseType,
      responseContent: responseContent.trim(),
      scheduleSettings: scheduleSettings,
      isEnabled: isEnabled,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _items[idx] = _items[idx].copyWith(rules: [..._items[idx].rules, rule]);
    return rule;
  }
}

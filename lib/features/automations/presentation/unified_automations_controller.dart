import 'package:flutter/foundation.dart';

import '../data/automation_service.dart';
import '../data/unified_automation_repository.dart';
import '../domain/automation_rule_models.dart';
import '../domain/unified_automation_models.dart';

enum AutomationFilterTab { all, sms, whatsapp, calls, active, inactive }

/// Manages unified cross-channel automation rules, counts, and filters.
class UnifiedAutomationsController extends ChangeNotifier {
  UnifiedAutomationsController({
    UnifiedAutomationRepository? repository,
    AutomationService? service,
  })  : _repository = repository ?? SampleUnifiedAutomationRepository(),
        _service = service ??
            (repository is AutomationService
                ? repository as AutomationService
                : null);

  final UnifiedAutomationRepository _repository;
  final AutomationService? _service;

  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;
  List<UnifiedAutomationRule> _rules = const [];
  List<AutomationRecord> _records = const [];
  AutomationFilterTab _selectedTab = AutomationFilterTab.all;
  String _searchQuery = '';

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  List<UnifiedAutomationRule> get allRules => _rules;
  List<AutomationRecord> get allRecords => _records;
  AutomationFilterTab get selectedTab => _selectedTab;
  String get searchQuery => _searchQuery;

  int get totalCount => _rules.length;
  int get activeCount =>
      _rules.where((r) => r.status == UnifiedRuleStatus.active).length;
  int get inactiveCount =>
      _rules.where((r) => r.status == UnifiedRuleStatus.inactive).length;
  int get failedCount =>
      _rules.where((r) => r.status == UnifiedRuleStatus.failed).length;

  List<UnifiedAutomationRule> get filteredRules {
    final q = _searchQuery.trim().toLowerCase();
    return _rules.where((rule) {
      final matchesTab = switch (_selectedTab) {
        AutomationFilterTab.all => true,
        AutomationFilterTab.sms => rule.channel == UnifiedChannel.sms,
        AutomationFilterTab.whatsapp => rule.channel == UnifiedChannel.whatsapp,
        AutomationFilterTab.calls => rule.channel == UnifiedChannel.call,
        AutomationFilterTab.active => rule.status == UnifiedRuleStatus.active,
        AutomationFilterTab.inactive =>
          rule.status != UnifiedRuleStatus.active,
      };
      final matchesQuery = q.isEmpty ||
          rule.name.toLowerCase().contains(q) ||
          rule.triggerType.toLowerCase().contains(q);
      return matchesTab && matchesQuery;
    }).toList();
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      if (_service != null) {
        _records = List<AutomationRecord>.from(
          await _service.fetchAutomations(),
        );
        _rules = _records.map((r) => r.toUnified()).toList();
      } else {
        _rules =
            List<UnifiedAutomationRule>.from(await _repository.fetchAllRules());
      }
    } on AutomationServiceException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Unable to load automations right now.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setFilter(AutomationFilterTab tab) {
    _selectedTab = tab;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<bool> saveAutomation({
    String? existingId,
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
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (_service != null) {
        final saved = existingId == null
            ? await _service.createAutomation(
                automationName: automationName,
                channel: channel,
                description: description,
                isEnabled: isEnabled,
                triggerType: triggerType,
                conditions: conditions,
                responseType: responseType,
                responseContent: responseContent,
                scheduleSettings: scheduleSettings,
              )
            : await _service.updateAutomation(
                automationId: existingId,
                automationName: automationName,
                channel: channel,
                description: description,
                isEnabled: isEnabled,
                triggerType: triggerType,
                conditions: conditions,
                responseType: responseType,
                responseContent: responseContent,
                scheduleSettings: scheduleSettings,
              );

        if (existingId == null) {
          _records = [saved, ..._records];
        } else {
          _records = _records
              .map((r) => r.id == existingId ? saved : r)
              .toList();
        }
        _rules = _records.map((r) => r.toUnified()).toList();
      } else {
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
        final unified = UnifiedAutomationRule(
          id: existingId ?? 'uni-${DateTime.now().millisecondsSinceEpoch}',
          name: automationName.trim(),
          channel: channel.toUnified,
          triggerType: triggerType.label,
          triggerConditions: (conditions['match_mode'] == 'keyword')
              ? 'Keywords: ${((conditions['keywords'] as List?) ?? []).join(', ')}'
              : triggerType.label,
          configuredResponse: responseContent.trim(),
          status: isEnabled
              ? UnifiedRuleStatus.active
              : UnifiedRuleStatus.inactive,
          createdDateLabel: 'Today',
          lastExecutionLabel: 'Not executed yet',
          totalExecutions: 0,
          successExecutions: 0,
          failedExecutions: 0,
        );
        if (existingId == null) {
          _rules = [unified, ..._rules];
        } else {
          _rules =
              _rules.map((r) => r.id == existingId ? unified : r).toList();
        }
      }
      return true;
    } on AutomationServiceException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Failed to save automation. Please try again.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> toggleRule(String id, bool enabled) async {
    final previousRules = List<UnifiedAutomationRule>.from(_rules);
    final previousRecords = List<AutomationRecord>.from(_records);
    _errorMessage = null;

    _rules = _rules
        .map(
          (r) => r.id == id
              ? r.copyWith(
                  status: enabled
                      ? UnifiedRuleStatus.active
                      : UnifiedRuleStatus.inactive,
                )
              : r,
        )
        .toList();
    _records = _records
        .map((r) => r.id == id ? r.copyWith(isEnabled: enabled) : r)
        .toList();
    notifyListeners();

    if (_service != null) {
      try {
        await _service.toggleAutomation(id, enabled);
      } on AutomationServiceException catch (e) {
        _rules = previousRules;
        _records = previousRecords;
        _errorMessage = e.message;
        notifyListeners();
        return false;
      } catch (_) {
        _rules = previousRules;
        _records = previousRecords;
        _errorMessage = 'Failed to update automation status. Changes reverted.';
        notifyListeners();
        return false;
      }
    }
    return true;
  }

  Future<void> deleteRule(String id) async {
    _rules = _rules.where((r) => r.id != id).toList();
    _records = _records.where((r) => r.id != id).toList();
    notifyListeners();

    if (_service != null) {
      try {
        await _service.deleteAutomation(id);
      } on AutomationServiceException catch (e) {
        _errorMessage = e.message;
        notifyListeners();
      }
    }
  }

  UnifiedAutomationRule? findById(String id) {
    for (final rule in _rules) {
      if (rule.id == id) return rule;
    }
    return null;
  }

  AutomationRecord? findRecordById(String id) {
    for (final record in _records) {
      if (record.id == id) return record;
    }
    return null;
  }
}

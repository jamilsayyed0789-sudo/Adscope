import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../sms_automation/data/sms_sender.dart';
import '../data/android_call_service.dart';
import '../data/call_repository.dart';
import '../data/method_channel_android_call_service.dart';
import '../domain/call_auto_reply_engine.dart';
import '../domain/call_models.dart';

/// State controller for Call Automation rules, event engine, history, and
/// Android permissions.
class CallController extends ChangeNotifier {
  CallController({
    CallRepository? repository,
    AndroidCallEventService? androidCallService,
    SmsSender? smsSender,
  })  : _repository = repository ?? SampleCallRepository(),
        _androidCallService = androidCallService ?? StubAndroidCallService() {
    _engine = CallAutoReplyEngine(
      smsSender: smsSender ?? PreviewOnlySmsSender(),
    );
  }

  final CallRepository _repository;
  final AndroidCallEventService _androidCallService;
  late final CallAutoReplyEngine _engine;
  StreamSubscription<IncomingCallEvent>? _callEventSub;

  bool _isLoading = true;
  bool _callAutomationEnabled = true;
  bool _smsSendingAuthorized = false;
  CallDashboardStats _stats = const CallDashboardStats(
    totalCallEvents: 0,
    successfulActions: 0,
    failedActions: 0,
  );
  List<CallAutomationRule> _rules = const [];
  List<CallEventLog> _history = const [];
  Map<CallPermissionType, bool> _permissions = const {};
  bool _isDefaultDialer = false;
  String _lastCallDiagnostic = '';
  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get callAutomationEnabled => _callAutomationEnabled;
  bool get smsSendingAuthorized => _smsSendingAuthorized;
  String get lastCallDiagnostic => _lastCallDiagnostic;
  String? get errorMessage => _errorMessage;
  CallDashboardStats get stats => _stats;
  List<CallAutomationRule> get rules => _rules;
  List<CallEventLog> get history => _history;
  Map<CallPermissionType, bool> get permissions => _permissions;
  bool get isDefaultDialer => _isDefaultDialer;
  List<String> get platformLimitations =>
      _androidCallService.getPlatformLimitations();

  int get activeRulesCount => _rules.where((r) => r.isActive).length;
  int get incomingEventsCount =>
      _history.where((e) => e.eventType == CallEventType.incomingCall).length;
  int get missedEventsCount =>
      _history.where((e) => e.eventType == CallEventType.missedCall).length;
  int get rejectedEventsCount =>
      _history.where((e) => e.eventType == CallEventType.rejectedCall).length;
  int get outgoingEventsCount =>
      _history.where((e) => e.eventType == CallEventType.outgoingCall).length;

  void setCallAutomationEnabled(bool enabled) {
    _callAutomationEnabled = enabled;
    _syncNativeConfig();
    notifyListeners();
  }

  void setSmsSendingAuthorized(bool authorized) {
    _smsSendingAuthorized = authorized;
    _syncNativeConfig();
    notifyListeners();
  }

  Future<void> _syncNativeConfig() {
    return _androidCallService.syncCallAutoReplyConfig(
      callAutomationEnabled: _callAutomationEnabled,
      smsSendingAuthorized: _smsSendingAuthorized,
      rules: _rules,
    );
  }

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();

    _stats = await _repository.fetchStats();
    _rules = List<CallAutomationRule>.from(await _repository.fetchRules());
    _history = List<CallEventLog>.from(await _repository.fetchEventHistory());
    _permissions = await _androidCallService.checkPermissions();
    _isDefaultDialer = await _androidCallService.isDefaultDialerApp();
    final savedConfig = await _androidCallService.getCallAutoReplyConfig();
    if (savedConfig != null) {
      _callAutomationEnabled =
          savedConfig['callAutomationEnabled'] as bool? ??
              _callAutomationEnabled;
      _smsSendingAuthorized =
          savedConfig['smsSendingAuthorized'] as bool? ?? _smsSendingAuthorized;
      _lastCallDiagnostic = savedConfig['lastDiagnostic'] as String? ?? '';
    }

    if (_androidCallService is MethodChannelAndroidCallService) {
      await _callEventSub?.cancel();
      _callEventSub = _androidCallService.callEvents.listen((event) {
        processCallEvent(event);
      });
    }
    await _syncNativeConfig();

    _isLoading = false;
    notifyListeners();
  }

  Future<CallProcessingResult> processCallEvent(
    IncomingCallEvent event, {
    bool whatsappTemplateEligible = false,
  }) async {
    final result = await _engine.processCallEvent(
      event: event,
      rules: _rules,
      callAutomationEnabled: _callAutomationEnabled,
      smsSendingAuthorized: _smsSendingAuthorized,
      whatsappTemplateEligible: whatsappTemplateEligible,
    );

    if (result.logEntry != null) {
      _history = [result.logEntry!, ..._history];
      _stats = CallDashboardStats(
        totalCallEvents: _stats.totalCallEvents + 1,
        successfulActions: _stats.successfulActions +
            (result.outcome == CallProcessingOutcome.replied ? 1 : 0),
        failedActions: _stats.failedActions +
            (result.outcome == CallProcessingOutcome.failedDelivery ? 1 : 0),
      );
      await _repository.logCallEvent(
        result.logEntry!,
        automationId: result.matchedRule?.id,
        occurredAt: event.occurredAt,
      );
      notifyListeners();
    }
    return result;
  }

  Future<bool> toggleRule(String id, bool isActive) async {
    final previous = List<CallAutomationRule>.from(_rules);
    _errorMessage = null;
    _rules = _rules
        .map((r) => r.id == id ? r.copyWith(isActive: isActive) : r)
        .toList();
    notifyListeners();
    try {
      await _repository.toggleRule(id, isActive);
      await _syncNativeConfig();
      return true;
    } catch (_) {
      _rules = previous;
      _errorMessage = 'Could not update call rule. Reverted.';
      notifyListeners();
      return false;
    }
  }

  Future<void> saveRule(CallAutomationRule rule) async {
    final index = _rules.indexWhere((r) => r.id == rule.id);
    if (index >= 0) {
      final updated = List<CallAutomationRule>.from(_rules);
      updated[index] = rule;
      _rules = updated;
    } else {
      _rules = [rule, ..._rules];
    }
    notifyListeners();

    final saved = await _repository.saveRule(rule);
    if (saved.id != rule.id) {
      _rules = _rules.map((r) => r.id == rule.id ? saved : r).toList();
      notifyListeners();
    }
    await _syncNativeConfig();
  }

  Future<void> deleteRule(String id) async {
    _rules = _rules.where((r) => r.id != id).toList();
    notifyListeners();
    await _repository.deleteRule(id);
    await _syncNativeConfig();
  }

  Future<void> requestPermission(CallPermissionType type) async {
    final granted = await _androidCallService.requestPermission(type);
    _permissions = {
      ..._permissions,
      type: granted,
    };
    notifyListeners();
  }

  @override
  void dispose() {
    _callEventSub?.cancel();
    super.dispose();
  }
}

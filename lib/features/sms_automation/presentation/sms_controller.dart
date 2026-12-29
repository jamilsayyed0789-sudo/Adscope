import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/android_sms_service.dart';
import '../data/sms_repository.dart';
import '../data/sms_sender.dart';
import '../domain/sms_auto_reply_engine.dart';
import '../domain/sms_models.dart';

/// State controller for SMS rules, activity history, auto-reply engine, and
/// Android permission status.
class SmsController extends ChangeNotifier {
  SmsController({
    SmsRepository? repository,
    AndroidSmsService? androidSmsService,
    SmsSender? smsSender,
  })  : _repository = repository ?? SampleSmsRepository(),
        _androidSmsService = androidSmsService ?? StubAndroidSmsService() {
    _smsSender = smsSender ?? PreviewOnlySmsSender();
    _engine = SmsAutoReplyEngine(sender: _smsSender);
  }

  final SmsRepository _repository;
  final AndroidSmsService _androidSmsService;
  late final SmsSender _smsSender;
  late final SmsAutoReplyEngine _engine;
  StreamSubscription<IncomingSmsEvent>? _smsEventSub;

  bool _isLoading = true;
  bool _smsAutomationEnabled = true;
  bool _deviceSendingAuthorized = false;
  SmsDashboardStats _stats = const SmsDashboardStats(
    smsSent: 0,
    monthlyLimit: 500,
    successfulReplies: 0,
    failedReplies: 0,
  );
  List<SmsAutomationRule> _rules = const [];
  List<SmsActivityLog> _logs = const [];
  Map<SmsPermissionType, AndroidPermissionState> _permissions = const {};
  bool _isDefaultSmsApp = false;
  String? _errorMessage;
  SmsAutoReplySettings _settings = const SmsAutoReplySettings();
  List<SimCardInfo> _availableSims = const [];
  int _dailySentCount = 0;

  bool get isLoading => _isLoading;
  bool get smsAutomationEnabled => _smsAutomationEnabled;
  bool get deviceSendingAuthorized => _deviceSendingAuthorized;
  SmsSendMode get sendMode => _smsSender.mode;
  SmsDashboardStats get stats => _stats;
  List<SmsAutomationRule> get rules => _rules;
  List<SmsActivityLog> get logs => _logs;
  Map<SmsPermissionType, AndroidPermissionState> get permissions => _permissions;
  bool get isDefaultSmsApp => _isDefaultSmsApp;
  String? get errorMessage => _errorMessage;
  SmsAutoReplySettings get settings => _settings;
  List<SimCardInfo> get availableSims => List.unmodifiable(_availableSims);
  int get dailySentCount => _dailySentCount;
  bool get isSelectedSimMissing {
    final selectedId = _settings.selectedSimSubscriptionId;
    if (selectedId == null || selectedId <= 0) return false;
    final phonePermGranted =
        _permissions[SmsPermissionType.readPhoneState] ==
            AndroidPermissionState.granted;
    if (!phonePermGranted && _availableSims.isEmpty) return false;
    return !_availableSims.any((s) => s.subscriptionId == selectedId && s.isActive);
  }
  String get restrictionNotice =>
      _androidSmsService.getPlatformRestrictionNotice();

  int get activeRulesCount => _rules.where((r) => r.isActive).length;
  int get inactiveRulesCount => _rules.where((r) => !r.isActive).length;

  void setSmsAutomationEnabled(bool enabled) {
    _smsAutomationEnabled = enabled;
    _settings = _settings.copyWith(autoReplyEnabled: enabled);
    notifyListeners();
  }

  void setDeviceSendingAuthorized(bool authorized) {
    _deviceSendingAuthorized = authorized;
    notifyListeners();
  }

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();

    _stats = await _repository.fetchStats();
    _rules = List<SmsAutomationRule>.from(await _repository.fetchRules());
    _logs = List<SmsActivityLog>.from(await _repository.fetchActivityLogs());
    _permissions = await _androidSmsService.checkPermissions();
    _isDefaultSmsApp = await _androidSmsService.isDefaultSmsApp();
    _settings = await _repository.fetchAutoReplySettings();
    _availableSims = await _androidSmsService.getAvailableSims();
    await _androidSmsService.syncAutoReplyConfig(
      settings: _settings,
      rules: _rules,
    );

    await _smsEventSub?.cancel();
    _smsEventSub = _androidSmsService.incomingSmsEvents.listen((event) {
      processIncomingSms(event);
    });

    _isLoading = false;
    notifyListeners();
  }

  Future<SmsProcessingResult> processIncomingSms(IncomingSmsEvent event) async {
    final result = await _engine.processIncomingSms(
      event: event,
      rules: _rules,
      smsAutomationEnabled: _smsAutomationEnabled,
      explicitlyAuthorized: _deviceSendingAuthorized,
      settings: _settings.copyWith(autoReplyEnabled: _smsAutomationEnabled),
      dailyCount: _dailySentCount,
      monthlyCount: _stats.smsSent,
    );

    if (result.logEntry != null) {
      _logs = [result.logEntry!, ..._logs];
      if (result.outcome == SmsProcessingOutcome.replied) {
        _dailySentCount++;
        _stats = SmsDashboardStats(
          smsSent: _stats.smsSent + 1,
          monthlyLimit: _stats.monthlyLimit,
          successfulReplies: _stats.successfulReplies + 1,
          failedReplies: _stats.failedReplies,
        );
      } else if (result.outcome == SmsProcessingOutcome.failedDelivery) {
        _stats = SmsDashboardStats(
          smsSent: _stats.smsSent,
          monthlyLimit: _stats.monthlyLimit,
          successfulReplies: _stats.successfulReplies,
          failedReplies: _stats.failedReplies + 1,
        );
      }
      await _repository.logExecution(
        result.logEntry!,
        automationId: result.matchedRule?.id,
        failureReason: result.reason,
      );
      notifyListeners();
    }
    return result;
  }

  Future<bool> toggleRule(String id, bool isActive) async {
    final previous = List<SmsAutomationRule>.from(_rules);
    _errorMessage = null;
    _rules = _rules
        .map((r) => r.id == id ? r.copyWith(isActive: isActive) : r)
        .toList();
    notifyListeners();
    try {
      await _repository.toggleRule(id, isActive);
      return true;
    } catch (_) {
      _rules = previous;
      _errorMessage = 'Could not update SMS rule. Reverted.';
      notifyListeners();
      return false;
    }
  }

  Future<void> saveRule(SmsAutomationRule rule) async {
    final index = _rules.indexWhere((r) => r.id == rule.id);
    if (index >= 0) {
      final updated = List<SmsAutomationRule>.from(_rules);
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
  }

  Future<void> deleteRule(String id) async {
    _rules = _rules.where((r) => r.id != id).toList();
    notifyListeners();
    await _repository.deleteRule(id);
  }

  Future<void> requestPermission(SmsPermissionType type) async {
    final updated = await _androidSmsService.requestPermission(type);
    _permissions = {
      ..._permissions,
      type: updated,
    };
    if (type == SmsPermissionType.readPhoneState &&
        updated == AndroidPermissionState.granted) {
      _availableSims = await _androidSmsService.getAvailableSims();
    }
    notifyListeners();
  }

  Future<void> refreshSims() async {
    _availableSims = await _androidSmsService.getAvailableSims();
    notifyListeners();
  }

  Future<void> selectSim(SimCardInfo sim) async {
    await updateAutoReplySettings(
      _settings.copyWith(
        selectedSimSubscriptionId: sim.subscriptionId,
        selectedSimLabel: sim.formattedLabel,
      ),
    );
  }

  Future<void> updateAutoReplySettings(SmsAutoReplySettings updated) async {
    _settings = updated;
    notifyListeners();
    await _repository.saveAutoReplySettings(updated, _rules);
    await _androidSmsService.syncAutoReplyConfig(
      settings: updated,
      rules: _rules,
    );
  }

  Future<void> openAppSettings() => _androidSmsService.openAppSettings();

  /// Sends a single user-initiated test SMS through the selected device SIM.
  Future<SmsSendResult> sendTestSms({
    required String recipient,
    required String message,
  }) async {
    final result = await _androidSmsService.sendDeviceSms(
      recipient: recipient.trim(),
      message: message.trim(),
      explicitlyAuthorized: true,
      subscriptionId: _settings.selectedSimSubscriptionId,
    );
    final log = SmsActivityLog(
      id: 'sms-test-${DateTime.now().millisecondsSinceEpoch}',
      ruleName: 'Manual Test SMS',
      maskedCustomerNumber: SmsAutoReplyEngine.maskPhoneNumber(recipient),
      receivedMessage: 'Manual test',
      automatedReply: result.success
          ? message.trim()
          : (result.errorMessage ?? message.trim()),
      dateTimeLabel: 'Just now',
      status: result.status,
      selectedSimLabel: _settings.selectedSimLabel,
      failureReason: result.errorMessage,
    );
    _logs = [log, ..._logs];
    notifyListeners();
    await _repository.logExecution(
      log,
      failureReason: result.errorMessage,
    );
    return result;
  }

  @override
  void dispose() {
    _smsEventSub?.cancel();
    super.dispose();
  }
}

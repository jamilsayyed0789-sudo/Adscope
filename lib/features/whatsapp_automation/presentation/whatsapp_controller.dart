import 'package:flutter/foundation.dart';

import '../data/whatsapp_api_service.dart';
import '../data/whatsapp_repository.dart';
import '../domain/whatsapp_models.dart';

/// State controller for WhatsApp Business connection, rules, templates, and logs.
class WhatsappController extends ChangeNotifier {
  WhatsappController({
    WhatsappRepository? repository,
    WhatsappApiService? apiService,
  })  : _repository = repository ?? SampleWhatsappRepository(),
        _apiService = apiService ?? StubWhatsappApiService();

  final WhatsappRepository _repository;
  final WhatsappApiService _apiService;

  bool _isLoading = true;
  bool _isBusy = false;
  WhatsappAccountInfo _account = const WhatsappAccountInfo(
    businessName: 'My Business',
    maskedPhoneNumber: 'Not connected',
    phoneNumberId: '—',
    wabaId: '—',
    status: WhatsappConnectionStatus.notConnected,
  );
  WhatsappUsageSummary _usage = const WhatsappUsageSummary(
    totalMessages: 0,
    successfulReplies: 0,
    failedMessages: 0,
    serviceMessages: 0,
    utilityMessages: 0,
    marketingMessages: 0,
    estimatedChargesLabel: '₹ 0.00',
  );
  List<WhatsappAutomationRule> _rules = const [];
  List<WhatsappTemplate> _templates = const [];
  List<WhatsappMessageLog> _history = const [];

  bool get isLoading => _isLoading;
  bool get isBusy => _isBusy;
  WhatsappAccountInfo get account => _account;
  WhatsappUsageSummary get usage => _usage;
  List<WhatsappAutomationRule> get rules => _rules;
  List<WhatsappTemplate> get templates => _templates;
  List<WhatsappMessageLog> get history => _history;

  int get activeRulesCount => _rules.where((r) => r.isActive).length;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();

    _account = await _apiService.getAccountStatus();
    _usage = await _repository.fetchUsageSummary();
    _rules = List<WhatsappAutomationRule>.from(await _repository.fetchRules());
    _templates =
        List<WhatsappTemplate>.from(await _repository.fetchTemplates());
    _history =
        List<WhatsappMessageLog>.from(await _repository.fetchMessageHistory());

    _isLoading = false;
    notifyListeners();
  }

  Future<void> connectDemo() async {
    _isBusy = true;
    notifyListeners();
    _account = await _apiService.connectWithMetaEmbeddedSignup();
    _isBusy = false;
    notifyListeners();
  }

  Future<void> disconnect() async {
    _isBusy = true;
    notifyListeners();
    _account = await _apiService.disconnect();
    _isBusy = false;
    notifyListeners();
  }

  Future<void> refreshTemplates() async {
    _isBusy = true;
    notifyListeners();
    _templates = await _apiService.syncTemplates(_templates);
    _isBusy = false;
    notifyListeners();
  }

  Future<void> toggleRule(String id, bool isActive) async {
    _rules = _rules
        .map((r) => r.id == id ? r.copyWith(isActive: isActive) : r)
        .toList();
    notifyListeners();
    await _repository.toggleRule(id, isActive);
  }

  Future<void> saveRule(WhatsappAutomationRule rule) async {
    final index = _rules.indexWhere((r) => r.id == rule.id);
    if (index >= 0) {
      final updated = List<WhatsappAutomationRule>.from(_rules);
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

  /// Creates a new template draft; always starts as [WhatsappTemplateStatus.pending]
  /// until confirmed by Meta / backend.
  void submitTemplateDraft({
    required String name,
    required WhatsappTemplateCategory category,
    required String body,
  }) {
    final draft = WhatsappTemplate(
      id: 'tpl-${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim().toLowerCase().replaceAll(' ', '_'),
      category: category,
      language: 'English (en)',
      body: body.trim(),
      status: WhatsappTemplateStatus.pending,
    );
    _templates = [draft, ..._templates];
    notifyListeners();
  }
}

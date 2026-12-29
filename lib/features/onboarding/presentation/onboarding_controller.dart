import 'package:flutter/foundation.dart';

import '../data/onboarding_persistence_service.dart';
import '../domain/onboarding_models.dart';

/// Connection status during WhatsApp onboarding (never simulates real Meta auth).
enum OnboardingWhatsappState { notConnected, pending, error }

/// Holds onboarding wizard state, per-step completion, and persistence flags.
class OnboardingController extends ChangeNotifier {
  OnboardingController({
    OnboardingPersistenceService? persistenceService,
  }) : _persistenceService =
            persistenceService ?? InMemoryOnboardingPersistenceService();

  final OnboardingPersistenceService _persistenceService;

  OnboardingBusinessProfile _businessProfile = const OnboardingBusinessProfile();
  bool _businessProfileCompleted = false;

  bool _smsSelected = true;
  bool _whatsappSelected = true;
  bool _callSelected = true;

  bool _smsPermissionReady = false;
  bool _callPermissionReady = false;
  bool _contactsPermissionReady = false;
  bool _notificationsReady = false;
  bool _backgroundGuidanceReviewed = false;

  OnboardingWhatsappState _whatsappState = OnboardingWhatsappState.notConnected;
  String _smsWelcomeReply =
      'Thanks for contacting us! We will get back to you shortly.';
  bool _smsConfigured = false;
  bool _callsConfigured = false;
  bool _setupCompleted = false;

  OnboardingBusinessProfile get businessProfile => _businessProfile;
  bool get businessProfileCompleted => _businessProfileCompleted;

  bool get smsSelected => _smsSelected;
  bool get whatsappSelected => _whatsappSelected;
  bool get callSelected => _callSelected;

  bool get smsPermissionReady => _smsPermissionReady;
  bool get callPermissionReady => _callPermissionReady;
  bool get contactsPermissionReady => _contactsPermissionReady;
  bool get notificationsReady => _notificationsReady;
  bool get backgroundGuidanceReviewed => _backgroundGuidanceReviewed;

  bool get permissionsReviewed =>
      _smsPermissionReady ||
      _callPermissionReady ||
      _notificationsReady ||
      _backgroundGuidanceReviewed;

  OnboardingWhatsappState get whatsappState => _whatsappState;
  bool get whatsappConnected => false; // Never marks real Meta connection without API.

  String get smsWelcomeReply => _smsWelcomeReply;
  bool get smsConfigured => _smsConfigured;
  bool get callsConfigured => _callsConfigured;
  bool get setupCompleted => _setupCompleted;

  int get completedChecklistCount {
    var count = 0;
    if (_businessProfileCompleted) count++;
    if (_smsConfigured) count++;
    if (_whatsappState == OnboardingWhatsappState.pending) count++;
    if (_callsConfigured) count++;
    if (permissionsReviewed) count++;
    return count;
  }

  double get checklistProgress => completedChecklistCount / 5.0;

  Future<bool> hasCompletedOnboarding() =>
      _persistenceService.hasCompletedOnboarding();

  void updateBusinessProfile(OnboardingBusinessProfile profile) {
    _businessProfile = profile;
    _businessProfileCompleted = profile.businessName.trim().isNotEmpty &&
        profile.businessEmail.trim().isNotEmpty &&
        profile.businessPhone.trim().isNotEmpty;
    notifyListeners();
  }

  void toggleChannel({bool? sms, bool? whatsapp, bool? call}) {
    if (sms != null) _smsSelected = sms;
    if (whatsapp != null) _whatsappSelected = whatsapp;
    if (call != null) _callSelected = call;
    notifyListeners();
  }

  void setPermissionStatus({
    bool? sms,
    bool? call,
    bool? contacts,
    bool? notifications,
    bool? backgroundGuidance,
  }) {
    if (sms != null) _smsPermissionReady = sms;
    if (call != null) _callPermissionReady = call;
    if (contacts != null) _contactsPermissionReady = contacts;
    if (notifications != null) _notificationsReady = notifications;
    if (backgroundGuidance != null) {
      _backgroundGuidanceReviewed = backgroundGuidance;
    }
    notifyListeners();
  }

  void setWhatsappState(OnboardingWhatsappState state) {
    _whatsappState = state;
    notifyListeners();
  }

  void updateSmsConfig(String replyTemplate) {
    _smsWelcomeReply = replyTemplate.trim();
    _smsConfigured = _smsWelcomeReply.isNotEmpty;
    notifyListeners();
  }

  void markCallsConfigured(bool value) {
    _callsConfigured = value;
    notifyListeners();
  }

  Future<void> completeSetup() async {
    _setupCompleted = true;
    await _persistenceService.markOnboardingCompleted();
    notifyListeners();
  }

  Future<void> resetOnboarding() async {
    _setupCompleted = false;
    await _persistenceService.resetOnboarding();
    notifyListeners();
  }
}

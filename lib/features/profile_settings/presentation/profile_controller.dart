import 'package:flutter/foundation.dart';

import '../data/device_permission_service.dart';
import '../data/profile_repository.dart';
import '../data/supabase_profile_repository.dart';
import '../domain/profile_models.dart';

/// State controller for Profile, Business Settings, Notifications, Permissions,
/// and Support Tickets.
class ProfileController extends ChangeNotifier {
  ProfileController({
    ProfileRepository? repository,
    DevicePermissionService? permissionService,
  })  : _repository = repository ?? SampleProfileRepository(),
        _permissionService =
            permissionService ?? StubDevicePermissionService();

  final ProfileRepository _repository;
  final DevicePermissionService _permissionService;

  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;
  UserProfileData? _profile;
  BusinessSettingsData? _businessSettings;
  NotificationPreferences _notifications = const NotificationPreferences();
  AppPreferencesData _appPreferences = const AppPreferencesData();
  Map<DevicePermissionKind, bool> _permissions = const {};
  List<SupportArticle> _articles = const [];
  final List<SupportTicketDraft> _submittedTickets = [];

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  UserProfileData? get profile => _profile;
  BusinessSettingsData? get businessSettings => _businessSettings;
  NotificationPreferences get notifications => _notifications;
  AppPreferencesData get appPreferences => _appPreferences;
  Map<DevicePermissionKind, bool> get permissions => _permissions;
  List<SupportArticle> get articles => _articles;
  List<SupportTicketDraft> get submittedTickets =>
      List.unmodifiable(_submittedTickets);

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
      _profile = await _repository.fetchProfile();
      _businessSettings = await _repository.fetchBusinessSettings();
      _notifications = await _repository.fetchNotificationPreferences();
      _appPreferences = await _repository.fetchAppPreferences();
      _articles = await _repository.fetchHelpArticles();
      _permissions = await _permissionService.checkAll();
    } on ProfileRepositoryException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Unable to load profile and business settings.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> saveProfile(UserProfileData updated) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _profile = await _repository.saveProfile(updated);
      if (_businessSettings != null) {
        _businessSettings = _businessSettings!.copyWith(
          businessName: updated.businessName,
          businessCategory: updated.businessCategory,
          address: updated.businessAddress,
        );
      }
      return true;
    } on ProfileRepositoryException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Failed to save profile changes. Please try again.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> saveBusinessSettings(BusinessSettingsData updated) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _businessSettings = await _repository.saveBusinessSettings(updated);
      if (_profile != null) {
        _profile = _profile!.copyWith(
          businessName: updated.businessName,
          businessCategory: updated.businessCategory,
          businessAddress: updated.address,
        );
      }
      return true;
    } on ProfileRepositoryException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Failed to save business settings. Please try again.';
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  void updateProfile(UserProfileData updated) {
    _profile = updated;
    notifyListeners();
  }

  void updateBusinessSettings(BusinessSettingsData updated) {
    _businessSettings = updated;
    notifyListeners();
  }

  Future<void> updateNotifications(NotificationPreferences updated) async {
    final enforced = updated.copyWith();
    _notifications = enforced;
    notifyListeners();
    try {
      _notifications = await _repository.saveNotificationPreferences(enforced);
      notifyListeners();
    } catch (_) {
      // Keep local state if remote table is not yet deployed.
    }
  }

  Future<void> togglePermission(DevicePermissionKind kind) async {
    final next = await _permissionService.toggleOrRequest(kind);
    _permissions = {..._permissions, kind: next};
    notifyListeners();
  }

  void submitSupportTicket(SupportTicketDraft ticket) {
    _submittedTickets.insert(0, ticket);
    notifyListeners();
  }

  Future<void> updateAppPreferences(AppPreferencesData updated) async {
    _appPreferences = updated;
    notifyListeners();
    try {
      _appPreferences = await _repository.saveAppPreferences(updated);
      notifyListeners();
    } catch (_) {
      // Keep local selection if app_preferences table is not yet deployed.
    }
  }

  Future<AccountDeletionSubmission> submitAccountDeletionRequest({
    String? reason,
  }) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();
    try {
      return await _repository.requestAccountDeletion(reason: reason);
    } on ProfileRepositoryException catch (e) {
      _errorMessage = e.message;
      return AccountDeletionSubmission(
        submittedToBackendQueue: false,
        statusMessage: e.message,
      );
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/auth_service.dart';
import '../domain/auth_models.dart';

/// Coordinates authentication UI state, loading, and session status
/// without coupling screens to a specific backend implementation.
class AuthController extends ChangeNotifier {
  AuthController({AuthService? authService})
      : _authService = authService ?? DemoAuthService() {
    _authSub = _authService.authStateChanges.listen((user) {
      _currentUser = user;
      notifyListeners();
    });
  }

  final AuthService _authService;
  StreamSubscription<AuthUser?>? _authSub;

  AuthUser? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  String? _rememberedEmail;
  String? _pendingVerificationEmail;
  bool _requiresEmailVerification = false;

  AuthUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get rememberedEmail => _rememberedEmail;
  String? get pendingVerificationEmail => _pendingVerificationEmail;
  bool get requiresEmailVerification => _requiresEmailVerification;

  Future<bool> restoreSession() async {
    try {
      _currentUser = await _authService.getCurrentUser();
      notifyListeners();
      return _currentUser != null;
    } catch (_) {
      return false;
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    _requiresEmailVerification = false;
    try {
      _currentUser = await _authService.signInWithEmail(
        email: email,
        password: password,
        rememberMe: rememberMe,
      );
      _rememberedEmail = rememberMe ? email.trim() : null;
      return true;
    } on EmailNotVerifiedException catch (e) {
      _pendingVerificationEmail = e.email;
      _requiresEmailVerification = true;
      _errorMessage = e.message;
      return false;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Unable to sign in right now. Please try again.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> register({
    required RegistrationData data,
    required String password,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      _pendingVerificationEmail = await _authService.register(
        data: data,
        password: password,
      );
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Unable to create account right now. Please try again.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _authService.sendPasswordResetLink(email: email.trim());
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Unable to send reset request. Please try again.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> resendVerificationEmail(String email) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _authService.resendVerificationEmail(email: email.trim());
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Unable to resend verification right now.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void updatePendingVerificationEmail(String email) {
    _pendingVerificationEmail = email.trim();
    notifyListeners();
  }

  Future<bool> updatePassword(String newPassword) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      await _authService.updatePassword(newPassword: newPassword);
      return true;
    } on AuthException catch (e) {
      _errorMessage = e.message;
      return false;
    } catch (_) {
      _errorMessage = 'Unable to update password right now.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    await _authService.signOut();
    _currentUser = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}

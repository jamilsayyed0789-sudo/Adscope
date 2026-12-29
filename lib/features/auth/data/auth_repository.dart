import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../../core/config/supabase_config.dart';
import '../../../core/services/supabase_service.dart';
import '../../../core/utils/network_timeout.dart';
import '../domain/auth_models.dart';
import 'auth_service.dart';

/// Production authentication repository backed by Supabase Auth & PostgreSQL.
class SupabaseAuthRepository implements AuthService {
  SupabaseAuthRepository({this.client});

  final sb.SupabaseClient? client;

  sb.SupabaseClient get _supabase => client ?? SupabaseService.client;

  @override
  Stream<AuthUser?> get authStateChanges =>
      _supabase.auth.onAuthStateChange.asyncMap((state) async {
        final user = state.session?.user;
        if (user == null || user.emailConfirmedAt == null) {
          return null;
        }
        return _hydrateUser(user);
      });

  @override
  Future<AuthUser?> getCurrentUser() async {
    final user = _supabase.auth.currentUser;
    if (user == null || user.emailConfirmedAt == null) {
      return null;
    }
    return _hydrateUser(user);
  }

  @override
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    try {
      final response = await withNetworkTimeout(
        _supabase.auth.signInWithPassword(
          email: email.trim(),
          password: password,
        ),
        message: 'Sign-in timed out. Check your connection and try again.',
      );
      final user = response.user;
      if (user == null) {
        throw const AuthException('Sign-in failed. Please try again.');
      }
      if (user.emailConfirmedAt == null) {
        await _supabase.auth.signOut();
        throw EmailNotVerifiedException(user.email ?? email.trim());
      }
      return _hydrateUser(user);
    } on EmailNotVerifiedException {
      rethrow;
    } on TimeoutException catch (e) {
      throw AuthException(
        e.message ?? 'Sign-in timed out. Check your connection and try again.',
      );
    } on sb.AuthException catch (e) {
      if (e.message.toLowerCase().contains('email not confirmed')) {
        throw EmailNotVerifiedException(email.trim());
      }
      throw AuthException(_mapAuthError(e.message));
    } catch (_) {
      throw const AuthException(
        'Unable to connect to authentication service. Check your network and try again.',
      );
    }
  }

  @override
  Future<String> register({
    required RegistrationData data,
    required String password,
  }) async {
    try {
      // Never send role from client; PostgreSQL trigger hardcodes 'customer'.
      final response = await withNetworkTimeout(
        _supabase.auth.signUp(
          email: data.email.trim(),
          password: password,
          emailRedirectTo: SupabaseConfig.authRedirectUrl,
          data: {
            'full_name': data.fullName.trim(),
            'business_name': data.businessName.trim(),
            'mobile_number': data.mobileNumber.trim(),
          },
        ),
        message: 'Registration timed out. Check your connection and try again.',
      );
      final user = response.user;
      if (user == null) {
        throw const AuthException('Unable to create account. Please try again.');
      }
      return user.email ?? data.email.trim();
    } on TimeoutException catch (e) {
      throw AuthException(
        e.message ?? 'Registration timed out. Check your connection and try again.',
      );
    } on sb.AuthException catch (e) {
      throw AuthException(_mapAuthError(e.message));
    } catch (_) {
      throw const AuthException(
        'Unable to create account right now. Check your network and try again.',
      );
    }
  }

  @override
  Future<void> sendPasswordResetLink({required String email}) async {
    try {
      await _supabase.auth.resetPasswordForEmail(
        email.trim(),
        redirectTo: SupabaseConfig.authRedirectUrl,
      );
    } on sb.AuthException catch (e) {
      throw AuthException(_mapAuthError(e.message));
    } catch (_) {
      throw const AuthException(
        'Unable to send password reset email right now. Please try again.',
      );
    }
  }

  @override
  Future<void> resendVerificationEmail({required String email}) async {
    try {
      await _supabase.auth.resend(
        type: sb.OtpType.signup,
        email: email.trim(),
        emailRedirectTo: SupabaseConfig.authRedirectUrl,
      );
    } on sb.AuthException catch (e) {
      throw AuthException(_mapAuthError(e.message));
    } catch (_) {
      throw const AuthException(
        'Unable to resend verification email right now. Please try again.',
      );
    }
  }

  @override
  Future<void> updatePassword({required String newPassword}) async {
    try {
      await _supabase.auth.updateUser(
        sb.UserAttributes(password: newPassword),
      );
    } on sb.AuthException catch (e) {
      throw AuthException(_mapAuthError(e.message));
    } catch (_) {
      throw const AuthException(
        'Unable to update password right now. Please try again.',
      );
    }
  }

  @override
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  Future<AuthUser> _hydrateUser(sb.User user) async {
    final meta = user.userMetadata ?? const <String, dynamic>{};
    var fullName = (meta['full_name'] as String?)?.trim() ?? 'Adsscope User';
    var businessName =
        (meta['business_name'] as String?)?.trim() ?? 'My Business';
    var role = 'customer';

    // Read profile/business/role from PostgreSQL if schema has been applied.
    // Fails softly to userMetadata if tables are not yet provisioned.
    try {
      final userRow = await _supabase
          .from('users')
          .select('role')
          .eq('id', user.id)
          .maybeSingle();
      if (userRow != null && userRow['role'] is String) {
        role = userRow['role'] as String;
      }
      final profileRow = await _supabase
          .from('user_profiles')
          .select('full_name')
          .eq('user_id', user.id)
          .maybeSingle();
      if (profileRow != null &&
          (profileRow['full_name'] as String?)?.isNotEmpty == true) {
        fullName = profileRow['full_name'] as String;
      }
      final bizRow = await _supabase
          .from('businesses')
          .select('business_name')
          .eq('user_id', user.id)
          .limit(1)
          .maybeSingle();
      if (bizRow != null &&
          (bizRow['business_name'] as String?)?.isNotEmpty == true) {
        businessName = bizRow['business_name'] as String;
      }
    } catch (_) {
      // Tables may not be migrated yet; keep safe metadata fallback.
    }

    return AuthUser(
      id: user.id,
      email: user.email ?? '',
      fullName: fullName,
      businessName: businessName,
      role: role,
      emailVerified: user.emailConfirmedAt != null,
    );
  }

  String _mapAuthError(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('invalid login credentials')) {
      return 'Invalid email or password. Please check your credentials and try again.';
    }
    if (lower.contains('user already registered')) {
      return 'An account with this email already exists. Please log in instead.';
    }
    if (lower.contains('rate limit') || lower.contains('too many requests')) {
      return 'Too many attempts. Please wait a moment and try again.';
    }
    if (lower.contains('invalid email') || lower.contains('unable to validate email')) {
      return 'Please enter a valid email address.';
    }
    return raw;
  }
}

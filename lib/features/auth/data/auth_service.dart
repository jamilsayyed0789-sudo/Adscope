import '../domain/auth_models.dart';

/// Backend-agnostic authentication contract for future API integration.
abstract interface class AuthService {
  Future<AuthUser?> getCurrentUser();

  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
    bool rememberMe = false,
  });

  Future<String> register({
    required RegistrationData data,
    required String password,
  });

  Future<void> sendPasswordResetLink({required String email});

  Future<void> resendVerificationEmail({required String email});

  Future<void> updatePassword({required String newPassword});

  Stream<AuthUser?> get authStateChanges;

  Future<void> signOut();
}

/// Temporary demo-mode implementation used for UI flow verification before
/// backend integration. Does not store passwords or hardcode credentials.
class DemoAuthService implements AuthService {
  DemoAuthService({this.latency = const Duration(milliseconds: 500)});

  final Duration latency;
  AuthUser? _currentUser;

  @override
  Future<AuthUser?> getCurrentUser() async => _currentUser;

  @override
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    await Future<void>.delayed(latency);

    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.contains('error')) {
      throw const AuthException(
        'Demo sign-in failed. Check your email or password and try again.',
      );
    }

    _currentUser = AuthUser(
      id: 'demo-user',
      email: email.trim(),
      fullName: 'Demo User',
      businessName: 'Adsscope Demo Business',
    );
    return _currentUser!;
  }

  @override
  Future<String> register({
    required RegistrationData data,
    required String password,
  }) async {
    await Future<void>.delayed(latency);
    return data.email.trim();
  }

  @override
  Future<void> sendPasswordResetLink({required String email}) async {
    await Future<void>.delayed(latency);
  }

  @override
  Future<void> resendVerificationEmail({required String email}) async {
    await Future<void>.delayed(latency);
  }

  @override
  Future<void> updatePassword({required String newPassword}) async {
    await Future<void>.delayed(latency);
  }

  @override
  Stream<AuthUser?> get authStateChanges => const Stream<AuthUser?>.empty();

  @override
  Future<void> signOut() async {
    _currentUser = null;
  }
}

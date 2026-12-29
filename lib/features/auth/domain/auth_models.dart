/// Authenticated user profile summary (never stores credentials).
class AuthUser {
  const AuthUser({
    required this.id,
    required this.email,
    required this.fullName,
    required this.businessName,
    this.role = 'customer',
    this.emailVerified = true,
  });

  final String id;
  final String email;
  final String fullName;
  final String businessName;
  final String role;
  final bool emailVerified;
}

/// Registration payload submitted to an [AuthService].
class RegistrationData {
  const RegistrationData({
    required this.fullName,
    required this.businessName,
    required this.email,
    required this.mobileNumber,
  });

  final String fullName;
  final String businessName;
  final String email;
  final String mobileNumber;
}

/// Domain exception raised by authentication operations.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Raised when an account exists but email verification has not been completed.
class EmailNotVerifiedException extends AuthException {
  const EmailNotVerifiedException(
    this.email, [
    super.message =
        'Please verify your email address before signing in. Check your inbox or resend the verification link.',
  ]);

  final String email;
}

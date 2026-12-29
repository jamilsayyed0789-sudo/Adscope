import 'package:flutter_test/flutter_test.dart';

import 'package:adsscope/core/config/supabase_config.dart';
import 'package:adsscope/features/auth/data/auth_service.dart';
import 'package:adsscope/features/auth/domain/auth_models.dart';
import 'package:adsscope/features/auth/presentation/auth_controller.dart';

class _UnverifiedAuthService extends DemoAuthService {
  @override
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    throw EmailNotVerifiedException(email);
  }
}

void main() {
  test('SupabaseConfig provides non-empty public URL and publishable key', () {
    expect(SupabaseConfig.projectUrl, startsWith('https://'));
    expect(SupabaseConfig.publishableKey, startsWith('sb_publishable_'));
    expect(SupabaseConfig.isConfigured, isTrue);
    expect(SupabaseConfig.authRedirectUrl, 'com.adsscope.app://login-callback/');
  });

  test('AuthController handles EmailNotVerifiedException and session lifecycle',
      () async {
    final unverifiedController = AuthController(
      authService: _UnverifiedAuthService(),
    );

    final ok = await unverifiedController.login(
      email: 'pending@sharma.in',
      password: 'Password123!',
      rememberMe: false,
    );
    expect(ok, isFalse);
    expect(unverifiedController.requiresEmailVerification, isTrue);
    expect(unverifiedController.pendingVerificationEmail, 'pending@sharma.in');
    unverifiedController.dispose();

    final demoController = AuthController(
      authService: DemoAuthService(latency: Duration.zero),
    );
    expect(await demoController.restoreSession(), isFalse);
    expect(
      await demoController.login(
        email: 'owner@sharma.in',
        password: 'Password123!',
        rememberMe: true,
      ),
      isTrue,
    );
    expect(await demoController.restoreSession(), isTrue);
    await demoController.logout();
    expect(demoController.isAuthenticated, isFalse);
    demoController.dispose();
  });
}

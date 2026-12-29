/// Public Supabase client configuration for Adsscope.
///
/// Only the public Project URL and Publishable Key are stored here.
/// Never place the Supabase secret or service_role key inside the Flutter app.
abstract final class SupabaseConfig {
  static const String projectUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://labhvsukmpfftnyumifg.supabase.co',
  );

  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_prRPClxYjaiNa7bOf9QT1w_yryBNyEX',
  );

  /// Android deep-link callback used for email verification & password resets.
  static const String authRedirectUrl = 'com.adsscope.app://login-callback/';

  static bool get isConfigured =>
      projectUrl.startsWith('https://') && publishableKey.isNotEmpty;
}

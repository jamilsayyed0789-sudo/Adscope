import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../../core/services/supabase_service.dart';
import '../domain/profile_models.dart';
import 'profile_repository.dart';

/// Exception thrown when Supabase profile or business persistence fails.
class ProfileRepositoryException implements Exception {
  const ProfileRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Supabase-backed repository for `users`, `user_profiles`, and `businesses`.
///
/// Always scopes queries and mutations to `auth.currentUser!.id`; never trusts
/// a client-supplied user ID or updates privileged columns like `role`.
class SupabaseProfileRepository implements ProfileRepository {
  SupabaseProfileRepository({this.client});

  final sb.SupabaseClient? client;
  final SampleProfileRepository _fallbackHelp = SampleProfileRepository();

  sb.SupabaseClient get _supabase => client ?? SupabaseService.client;

  String _requireUserId() {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw const ProfileRepositoryException(
        'Your session has expired. Please sign in again.',
      );
    }
    return user.id;
  }

  @override
  Future<UserProfileData> fetchProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw const ProfileRepositoryException(
        'Please sign in to load your profile.',
      );
    }
    final meta = user.userMetadata ?? const <String, dynamic>{};

    try {
      final userRow = await _supabase
          .from('users')
          .select('email, mobile_number, account_status, email_verified, created_at')
          .eq('id', user.id)
          .maybeSingle();

      final profileRow = await _supabase
          .from('user_profiles')
          .select('full_name, avatar_url')
          .eq('user_id', user.id)
          .maybeSingle();

      final bizRow = await _supabase
          .from('businesses')
          .select('business_name, category, address')
          .eq('user_id', user.id)
          .limit(1)
          .maybeSingle();

      final createdAtRaw =
          (userRow?['created_at'] as String?) ?? user.createdAt;
      final createdLabel = _formatDate(createdAtRaw);

      return UserProfileData(
        fullName: (profileRow?['full_name'] as String?)?.trim().isNotEmpty ==
                true
            ? (profileRow!['full_name'] as String).trim()
            : ((meta['full_name'] as String?)?.trim() ?? 'Adsscope User'),
        email: (userRow?['email'] as String?) ?? (user.email ?? ''),
        mobileNumber: (userRow?['mobile_number'] as String?) ??
            ((meta['mobile_number'] as String?) ?? ''),
        businessName:
            (bizRow?['business_name'] as String?)?.trim().isNotEmpty == true
                ? (bizRow!['business_name'] as String).trim()
                : ((meta['business_name'] as String?)?.trim() ?? 'My Business'),
        businessCategory: (bizRow?['category'] as String?) ?? 'Retail & Shop',
        businessAddress: (bizRow?['address'] as String?) ?? '',
        accountStatus: _formatStatus(
          userRow?['account_status'] as String?,
          user.emailConfirmedAt != null,
        ),
        accountCreatedLabel: createdLabel,
        isVerified: (userRow?['email_verified'] as bool?) ??
            (user.emailConfirmedAt != null),
        avatarUrl: profileRow?['avatar_url'] as String?,
      );
    } on sb.PostgrestException catch (e) {
      throw ProfileRepositoryException(_mapPostgrestError(e));
    }
  }

  @override
  Future<UserProfileData> saveProfile(UserProfileData profile) async {
    final userId = _requireUserId();
    final now = DateTime.now().toUtc().toIso8601String();

    try {
      await _supabase
          .from('user_profiles')
          .update({
            'full_name': profile.fullName.trim(),
            'avatar_url': profile.avatarUrl?.trim().isEmpty == true
                ? null
                : profile.avatarUrl?.trim(),
            'updated_at': now,
          })
          .eq('user_id', userId);

      // Update mobile_number only; never update role or email here.
      await _supabase
          .from('users')
          .update({
            'mobile_number': profile.mobileNumber.trim(),
            'updated_at': now,
          })
          .eq('id', userId);

      final existingBiz = await _supabase
          .from('businesses')
          .select('id')
          .eq('user_id', userId)
          .limit(1)
          .maybeSingle();

      if (existingBiz != null) {
        await _supabase
            .from('businesses')
            .update({
              'business_name': profile.businessName.trim(),
              'category': profile.businessCategory.trim(),
              'address': profile.businessAddress.trim(),
              'updated_at': now,
            })
            .eq('id', existingBiz['id'] as String)
            .eq('user_id', userId);
      }

      return profile;
    } on sb.PostgrestException catch (e) {
      throw ProfileRepositoryException(_mapPostgrestError(e));
    }
  }

  @override
  Future<BusinessSettingsData> fetchBusinessSettings() async {
    final userId = _requireUserId();
    try {
      final row = await _supabase
          .from('businesses')
          .select(
            'business_name, category, contact_email, contact_phone, address, '
            'city, state, pin_code, country, website, working_hours, timezone, '
            'default_signature',
          )
          .eq('user_id', userId)
          .limit(1)
          .maybeSingle();

      if (row == null) {
        return const BusinessSettingsData(
          businessName: 'My Business',
          contactEmail: '',
          contactPhone: '',
          workingHours: '10:00 AM – 8:30 PM (Mon–Sat)',
          timeZone: 'India Standard Time (IST · UTC+05:30)',
          defaultSignature: '— Team Adsscope',
        );
      }

      return BusinessSettingsData(
        businessName: (row['business_name'] as String?) ?? 'My Business',
        businessCategory: (row['category'] as String?) ?? 'Retail & Shop',
        contactEmail: (row['contact_email'] as String?) ?? '',
        contactPhone: (row['contact_phone'] as String?) ?? '',
        address: (row['address'] as String?) ?? '',
        city: (row['city'] as String?) ?? '',
        state: (row['state'] as String?) ?? '',
        pinCode: (row['pin_code'] as String?) ?? '',
        country: (row['country'] as String?) ?? 'India',
        website: (row['website'] as String?) ?? '',
        workingHours: (row['working_hours'] as String?) ??
            '10:00 AM – 8:30 PM (Mon–Sat)',
        timeZone: (row['timezone'] as String?) ??
            'India Standard Time (IST · UTC+05:30)',
        defaultSignature: (row['default_signature'] as String?) ?? '',
      );
    } on sb.PostgrestException catch (e) {
      throw ProfileRepositoryException(_mapPostgrestError(e));
    }
  }

  @override
  Future<BusinessSettingsData> saveBusinessSettings(
    BusinessSettingsData settings,
  ) async {
    final userId = _requireUserId();
    final now = DateTime.now().toUtc().toIso8601String();
    final payload = {
      'business_name': settings.businessName.trim(),
      'category': settings.businessCategory.trim(),
      'contact_email': settings.contactEmail.trim(),
      'contact_phone': settings.contactPhone.trim(),
      'address': settings.address.trim(),
      'city': settings.city.trim(),
      'state': settings.state.trim(),
      'pin_code': settings.pinCode.trim().isEmpty
          ? null
          : settings.pinCode.trim(),
      'country': settings.country.trim().isEmpty
          ? 'India'
          : settings.country.trim(),
      'website':
          settings.website.trim().isEmpty ? null : settings.website.trim(),
      'working_hours': settings.workingHours.trim(),
      'timezone': settings.timeZone.trim(),
      'default_signature': settings.defaultSignature.trim(),
      'updated_at': now,
    };

    try {
      final existing = await _supabase
          .from('businesses')
          .select('id')
          .eq('user_id', userId)
          .limit(1)
          .maybeSingle();

      if (existing != null) {
        await _supabase
            .from('businesses')
            .update(payload)
            .eq('id', existing['id'] as String)
            .eq('user_id', userId);
      } else {
        await _supabase.from('businesses').insert({
          'user_id': userId,
          ...payload,
        });
      }
      return settings;
    } on sb.PostgrestException catch (e) {
      throw ProfileRepositoryException(_mapPostgrestError(e));
    }
  }

  @override
  Future<List<SupportArticle>> fetchHelpArticles() =>
      _fallbackHelp.fetchHelpArticles();

  String _formatDate(String raw) {
    final dt = DateTime.tryParse(raw)?.toLocal();
    if (dt == null) return '—';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
  }

  String _formatStatus(String? raw, bool emailConfirmed) {
    return switch (raw) {
      'active' => 'Active',
      'pending_verification' => 'Pending Verification',
      'suspended' => 'Suspended',
      _ => emailConfirmed ? 'Active' : 'Pending Verification',
    };
  }

  String _mapPostgrestError(sb.PostgrestException e) {
    if (e.code == '42501') {
      return 'Permission denied by database security policy.';
    }
    if (e.code == '23514' && e.message.contains('pin_code')) {
      return 'PIN code must be a valid 6-digit number.';
    }
    return e.message;
  }

  @override
  Future<NotificationPreferences> fetchNotificationPreferences() async {
    final userId = _requireUserId();
    try {
      final row = await _supabase
          .from('notification_settings')
          .select()
          .eq('user_id', userId)
          .maybeSingle();

      if (row == null) {
        return const NotificationPreferences();
      }
      return NotificationPreferences(
        smsAlerts: row['sms_alerts'] as bool? ?? true,
        whatsappAlerts: row['whatsapp_alerts'] as bool? ?? true,
        callAlerts: row['call_alerts'] as bool? ?? true,
        failedAlerts: row['failed_alerts'] as bool? ?? true,
        usageNotifications: row['usage_notifications'] as bool? ?? true,
        lowSmsWarnings: row['low_sms_warnings'] as bool? ?? true,
        subscriptionNotifications:
            row['subscription_notifications'] as bool? ?? true,
        productUpdates: row['product_updates'] as bool? ?? false,
        securityAlerts: true,
      );
    } on sb.PostgrestException catch (e) {
      throw ProfileRepositoryException(_mapPostgrestError(e));
    }
  }

  @override
  Future<NotificationPreferences> saveNotificationPreferences(
    NotificationPreferences prefs,
  ) async {
    final userId = _requireUserId();
    final safePrefs = prefs.copyWith();
    try {
      await _supabase.from('notification_settings').upsert({
        'user_id': userId,
        'sms_alerts': safePrefs.smsAlerts,
        'whatsapp_alerts': safePrefs.whatsappAlerts,
        'call_alerts': safePrefs.callAlerts,
        'failed_alerts': safePrefs.failedAlerts,
        'usage_notifications': safePrefs.usageNotifications,
        'low_sms_warnings': safePrefs.lowSmsWarnings,
        'subscription_notifications': safePrefs.subscriptionNotifications,
        'product_updates': safePrefs.productUpdates,
        'security_alerts': true,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });
      return safePrefs;
    } on sb.PostgrestException catch (e) {
      throw ProfileRepositoryException(_mapPostgrestError(e));
    }
  }

  @override
  Future<AppPreferencesData> fetchAppPreferences() async {
    final userId = _requireUserId();
    try {
      final row = await _supabase
          .from('app_preferences')
          .select('language_code, theme_mode')
          .eq('user_id', userId)
          .maybeSingle();

      if (row == null) return const AppPreferencesData();
      return AppPreferencesData(
        languageCode: (row['language_code'] as String?) ?? 'en',
        themeMode: (row['theme_mode'] as String?) ?? 'dark',
      );
    } on sb.PostgrestException {
      // Fallback safely if migration is not yet executed.
      return const AppPreferencesData();
    }
  }

  @override
  Future<AppPreferencesData> saveAppPreferences(
    AppPreferencesData prefs,
  ) async {
    final userId = _requireUserId();
    try {
      await _supabase.from('app_preferences').upsert({
        'user_id': userId,
        'language_code': prefs.languageCode,
        'theme_mode': prefs.themeMode,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });
      return prefs;
    } on sb.PostgrestException catch (e) {
      throw ProfileRepositoryException(_mapPostgrestError(e));
    }
  }

  @override
  Future<AccountDeletionSubmission> requestAccountDeletion({
    String? reason,
  }) async {
    final userId = _requireUserId();
    try {
      await _supabase.from('account_deletion_requests').insert({
        'user_id': userId,
        'reason': reason?.trim(),
        'status': 'pending',
      });
      return const AccountDeletionSubmission(
        submittedToBackendQueue: true,
        statusMessage:
            'Deletion request recorded as pending. Permanent purge requires backend worker execution.',
      );
    } on sb.PostgrestException catch (e) {
      throw ProfileRepositoryException(_mapPostgrestError(e));
    }
  }
}

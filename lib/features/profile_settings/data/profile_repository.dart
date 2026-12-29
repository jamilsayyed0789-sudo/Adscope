import '../domain/profile_models.dart';

/// Contract for profile, business settings, and help center content.
abstract interface class ProfileRepository {
  Future<UserProfileData> fetchProfile();
  Future<UserProfileData> saveProfile(UserProfileData profile);
  Future<BusinessSettingsData> fetchBusinessSettings();
  Future<BusinessSettingsData> saveBusinessSettings(
    BusinessSettingsData settings,
  );
  Future<List<SupportArticle>> fetchHelpArticles();
  Future<NotificationPreferences> fetchNotificationPreferences();
  Future<NotificationPreferences> saveNotificationPreferences(
    NotificationPreferences prefs,
  );
  Future<AppPreferencesData> fetchAppPreferences();
  Future<AppPreferencesData> saveAppPreferences(AppPreferencesData prefs);
  Future<AccountDeletionSubmission> requestAccountDeletion({String? reason});
}

/// Sample local repository matching Stitch 9.1–9.8.
class SampleProfileRepository implements ProfileRepository {
  @override
  Future<UserProfileData> fetchProfile() async {
    return const UserProfileData(
      fullName: 'Rajesh Sharma',
      email: 'rajesh@sharmaelectronics.in',
      mobileNumber: '+91 98204 51230',
      businessName: 'Sharma Electronics',
      businessCategory: 'Retail & Shop',
      businessAddress: 'MG Road, Pune, Maharashtra',
      accountStatus: 'Active',
      accountCreatedLabel: '14 Aug 2026',
      isVerified: true,
    );
  }

  @override
  Future<UserProfileData> saveProfile(UserProfileData profile) async => profile;

  @override
  Future<BusinessSettingsData> fetchBusinessSettings() async {
    return const BusinessSettingsData(
      businessName: 'Sharma Electronics',
      contactEmail: 'rajesh@sharmaelectronics.in',
      contactPhone: '+91 98204 51230',
      workingHours: '10:00 AM – 8:30 PM (Mon–Sat)',
      timeZone: 'India Standard Time (IST · UTC+05:30)',
      defaultSignature: '— Team Sharma Electronics',
      businessCategory: 'Retail & Shop',
      address: 'MG Road',
      city: 'Pune',
      state: 'Maharashtra',
      pinCode: '411001',
      country: 'India',
    );
  }

  @override
  Future<BusinessSettingsData> saveBusinessSettings(
    BusinessSettingsData settings,
  ) async =>
      settings;

  @override
  Future<List<SupportArticle>> fetchHelpArticles() async {
    return const [
      SupportArticle(
        id: 'help-1',
        title: 'SMS Automation Guide',
        category: 'SMS Automation',
        summary:
            'Configure incoming SMS triggers, keyword matching, and Android SMS permissions.',
      ),
      SupportArticle(
        id: 'help-2',
        title: 'WhatsApp Business Connection Guide',
        category: 'WhatsApp',
        summary:
            'Connect your verified Meta Business account via official Embedded Signup and sync approved templates.',
      ),
      SupportArticle(
        id: 'help-3',
        title: 'Call Automation Setup Guide',
        category: 'Calls',
        summary:
            'Enable Phone State access and understand Android OS/OEM call detection behavior.',
      ),
      SupportArticle(
        id: 'help-4',
        title: 'Billing, Quotas & Meta Charges',
        category: 'Billing',
        summary:
            'Understand monthly SMS subscription quotas, provisional plans, and Meta WhatsApp conversation fees.',
      ),
      SupportArticle(
        id: 'help-5',
        title: 'Why are background automations paused?',
        category: 'FAQ',
        summary:
            'Check Android battery optimization settings and ensure required runtime permissions are granted.',
      ),
    ];
  }

  NotificationPreferences _notificationPreferences =
      const NotificationPreferences();

  @override
  Future<NotificationPreferences> fetchNotificationPreferences() async =>
      _notificationPreferences;

  @override
  Future<NotificationPreferences> saveNotificationPreferences(
    NotificationPreferences prefs,
  ) async {
    _notificationPreferences = prefs.copyWith();
    return _notificationPreferences;
  }

  AppPreferencesData _appPreferences = const AppPreferencesData();

  @override
  Future<AppPreferencesData> fetchAppPreferences() async => _appPreferences;

  @override
  Future<AppPreferencesData> saveAppPreferences(AppPreferencesData prefs) async {
    _appPreferences = prefs;
    return _appPreferences;
  }

  @override
  Future<AccountDeletionSubmission> requestAccountDeletion({
    String? reason,
  }) async {
    return const AccountDeletionSubmission(
      submittedToBackendQueue: false,
      statusMessage:
          'Account deletion backend processor is pending deployment. No account data was deleted.',
    );
  }
}

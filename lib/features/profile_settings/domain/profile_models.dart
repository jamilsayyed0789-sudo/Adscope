/// User profile details displayed & edited in Profile & Settings.
class UserProfileData {
  const UserProfileData({
    required this.fullName,
    required this.email,
    required this.mobileNumber,
    required this.businessName,
    required this.businessCategory,
    required this.businessAddress,
    required this.accountStatus,
    required this.accountCreatedLabel,
    required this.isVerified,
    this.avatarUrl,
  });

  final String fullName;
  final String email;
  final String mobileNumber;
  final String businessName;
  final String businessCategory;
  final String businessAddress;
  final String accountStatus;
  final String accountCreatedLabel;
  final bool isVerified;
  final String? avatarUrl;

  UserProfileData copyWith({
    String? fullName,
    String? email,
    String? mobileNumber,
    String? businessName,
    String? businessCategory,
    String? businessAddress,
    String? avatarUrl,
  }) {
    return UserProfileData(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      businessName: businessName ?? this.businessName,
      businessCategory: businessCategory ?? this.businessCategory,
      businessAddress: businessAddress ?? this.businessAddress,
      accountStatus: accountStatus,
      accountCreatedLabel: accountCreatedLabel,
      isVerified: isVerified,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }
}

/// Business settings & default auto-reply signature.
class BusinessSettingsData {
  const BusinessSettingsData({
    required this.businessName,
    required this.contactEmail,
    required this.contactPhone,
    required this.workingHours,
    required this.timeZone,
    required this.defaultSignature,
    this.businessCategory = 'Retail & Shop',
    this.address = '',
    this.city = '',
    this.state = '',
    this.pinCode = '',
    this.country = 'India',
    this.website = '',
  });

  final String businessName;
  final String contactEmail;
  final String contactPhone;
  final String workingHours;
  final String timeZone;
  final String defaultSignature;
  final String businessCategory;
  final String address;
  final String city;
  final String state;
  final String pinCode;
  final String country;
  final String website;

  BusinessSettingsData copyWith({
    String? businessName,
    String? contactEmail,
    String? contactPhone,
    String? workingHours,
    String? timeZone,
    String? defaultSignature,
    String? businessCategory,
    String? address,
    String? city,
    String? state,
    String? pinCode,
    String? country,
    String? website,
  }) {
    return BusinessSettingsData(
      businessName: businessName ?? this.businessName,
      contactEmail: contactEmail ?? this.contactEmail,
      contactPhone: contactPhone ?? this.contactPhone,
      workingHours: workingHours ?? this.workingHours,
      timeZone: timeZone ?? this.timeZone,
      defaultSignature: defaultSignature ?? this.defaultSignature,
      businessCategory: businessCategory ?? this.businessCategory,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      pinCode: pinCode ?? this.pinCode,
      country: country ?? this.country,
      website: website ?? this.website,
    );
  }
}

/// Local notification preference toggles.
class NotificationPreferences {
  const NotificationPreferences({
    this.smsAlerts = true,
    this.whatsappAlerts = true,
    this.callAlerts = true,
    this.failedAlerts = true,
    this.usageNotifications = true,
    this.lowSmsWarnings = true,
    this.subscriptionNotifications = true,
    this.productUpdates = false,
    this.securityAlerts = true,
  });

  final bool smsAlerts;
  final bool whatsappAlerts;
  final bool callAlerts;
  final bool failedAlerts;
  final bool usageNotifications;
  final bool lowSmsWarnings;
  final bool subscriptionNotifications;
  final bool productUpdates;
  /// Security-critical alerts cannot be silently disabled.
  final bool securityAlerts;

  NotificationPreferences copyWith({
    bool? smsAlerts,
    bool? whatsappAlerts,
    bool? callAlerts,
    bool? failedAlerts,
    bool? usageNotifications,
    bool? lowSmsWarnings,
    bool? subscriptionNotifications,
    bool? productUpdates,
  }) {
    return NotificationPreferences(
      smsAlerts: smsAlerts ?? this.smsAlerts,
      whatsappAlerts: whatsappAlerts ?? this.whatsappAlerts,
      callAlerts: callAlerts ?? this.callAlerts,
      failedAlerts: failedAlerts ?? this.failedAlerts,
      usageNotifications: usageNotifications ?? this.usageNotifications,
      lowSmsWarnings: lowSmsWarnings ?? this.lowSmsWarnings,
      subscriptionNotifications:
          subscriptionNotifications ?? this.subscriptionNotifications,
      productUpdates: productUpdates ?? this.productUpdates,
      securityAlerts: true,
    );
  }
}

/// Android runtime & special-access permission items.
enum DevicePermissionKind {
  sms,
  phoneCallState,
  contacts,
  notifications,
  backgroundActivity,
}

/// Help center article or FAQ item.
class SupportArticle {
  const SupportArticle({
    required this.id,
    required this.title,
    required this.category,
    required this.summary,
  });

  final String id;
  final String title;
  final String category;
  final String summary;
}

/// Support ticket payload submitted in local demo mode.
class SupportTicketDraft {
  const SupportTicketDraft({
    required this.subject,
    required this.category,
    required this.description,
    this.attachmentName,
  });

  final String subject;
  final String category;
  final String description;
  final String? attachmentName;
}

/// App preferences (language & theme metadata).
class AppPreferencesData {
  const AppPreferencesData({
    this.languageCode = 'en',
    this.themeMode = 'dark',
  });

  final String languageCode;
  final String themeMode;

  String get languageLabel => switch (languageCode) {
        'hi' => 'Hindi (Preview)',
        _ => 'English',
      };

  AppPreferencesData copyWith({
    String? languageCode,
    String? themeMode,
  }) {
    return AppPreferencesData(
      languageCode: languageCode ?? this.languageCode,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}

/// Result of submitting an account deletion request.
class AccountDeletionSubmission {
  const AccountDeletionSubmission({
    required this.submittedToBackendQueue,
    required this.statusMessage,
  });

  final bool submittedToBackendQueue;
  final String statusMessage;
}

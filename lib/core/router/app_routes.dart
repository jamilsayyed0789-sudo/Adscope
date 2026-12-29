/// Named route paths for Adsscope.
abstract final class AppRoutes {
  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String onboardingSlides = '/onboarding/slides';
  static const String onboardingBusinessSetup = '/onboarding/business';
  static const String onboardingSelectChannels = '/onboarding/channels';
  static const String onboardingPermissions = '/onboarding/permissions';
  static const String onboardingWhatsappSetup = '/onboarding/whatsapp';
  static const String onboardingSmsConfig = '/onboarding/sms';
  static const String onboardingComplete = '/onboarding/complete';
  static const String firstTimeDashboard = '/onboarding/first-time-dashboard';

  static const String login = '/login';
  static const String phoneOtpLogin = '/login/otp';
  static const String register = '/register';
  static const String registrationSuccess = '/register/success';
  static const String forgotPassword = '/forgot-password';
  static const String resetLinkConfirmation = '/reset-link-confirmation';
  static const String emailVerification = '/email-verification';

  static const String mainShell = '/main';
  static const String channelPlaceholder = '/channel-placeholder';
  static const String notifications = '/notifications';

  static const String smsDashboard = '/sms';
  static const String smsRulesList = '/sms/rules';
  static const String smsCreateRule = '/sms/create';
  static const String smsReplyEditor = '/sms/reply-editor';
  static const String smsRuleDetails = '/sms/details';
  static const String smsPermissions = '/sms/permissions';
  static const String smsActivityHistory = '/sms/activity';
  static const String smsStates = '/sms/states';
  static const String simSmsSettings = '/sms/sim-settings';

  static const String whatsappDashboard = '/whatsapp';
  static const String whatsappConnection = '/whatsapp/connection';
  static const String whatsappRulesList = '/whatsapp/rules';
  static const String whatsappCreateRule = '/whatsapp/create';
  static const String whatsappReplyEditor = '/whatsapp/reply-editor';
  static const String whatsappTemplates = '/whatsapp/templates';
  static const String whatsappHistory = '/whatsapp/history';
  static const String whatsappUsage = '/whatsapp/usage';
  static const String whatsappStates = '/whatsapp/states';

  static const String callDashboard = '/calls';
  static const String callEventTypes = '/calls/event-types';
  static const String callCreateRule = '/calls/create';
  static const String callRulesList = '/calls/rules';
  static const String callRuleDetails = '/calls/details';
  static const String callPermissions = '/calls/permissions';
  static const String callHistory = '/calls/history';
  static const String callStates = '/calls/states';

  static const String automationDetails = '/automations/details';
  static const String automationBuilder = '/automations/builder';
  static const String chooseAutomationType = '/automations/choose-type';
  static const String activityDetails = '/activity/details';
  static const String automationActivityStates = '/activity/states';

  static const String planComparison = '/subscription/plans';
  static const String paymentHistory = '/subscription/history';
  static const String invoiceDetails = '/subscription/invoice';
  static const String upgradeConfirmation = '/subscription/manage';
  static const String smsUsageDashboard = '/subscription/sms-usage';
  static const String paymentCheckout = '/subscription/checkout';
  static const String billingAlerts = '/subscription/alerts';

  static const String editProfile = '/profile/edit';
  static const String businessInfo = '/profile/business';
  static const String notificationSettings = '/profile/notifications';
  static const String accountSecurity = '/profile/security';
  static const String androidPermissions = '/profile/permissions';
  static const String helpSupport = '/profile/help';
  static const String createSupportTicket = '/profile/ticket';
  static const String legalSupport = '/profile/legal';
  static const String privacySettings = '/profile/privacy';
  static const String accountDeletion = '/profile/delete-account';
  static const String appPreferences = '/profile/preferences';
  static const String aboutAdsscope = '/profile/about';
}

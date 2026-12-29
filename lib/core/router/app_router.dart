import 'package:flutter/material.dart';

import '../../features/activity_history/presentation/activity_controller.dart';
import '../../features/activity_history/presentation/activity_details_screen.dart';
import '../../features/activity_history/presentation/automation_activity_states_screen.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/email_verification_screen.dart';
import '../../features/auth/presentation/forgot_password_screen.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/phone_otp_login_screen.dart';
import '../../features/auth/presentation/registration_screen.dart';
import '../../features/auth/presentation/registration_success_screen.dart';
import '../../features/auth/presentation/reset_link_confirmation_screen.dart';
import '../../features/automations/domain/automation_rule_models.dart';
import '../../features/automations/domain/unified_automation_models.dart';
import '../../features/automations/presentation/automation_details_screen.dart';
import '../../features/automations/presentation/automation_rule_builder_screen.dart';
import '../../features/automations/presentation/channel_placeholder_screen.dart';
import '../../features/automations/presentation/choose_automation_type_screen.dart';
import '../../features/automations/presentation/unified_automations_controller.dart';
import '../../features/call_automation/domain/call_models.dart';
import '../../features/call_automation/presentation/call_automation_details_screen.dart';
import '../../features/call_automation/presentation/call_automation_list_screen.dart';
import '../../features/call_automation/presentation/call_controller.dart';
import '../../features/call_automation/presentation/call_dashboard_screen.dart';
import '../../features/call_automation/presentation/call_event_history_screen.dart';
import '../../features/call_automation/presentation/call_event_types_screen.dart';
import '../../features/call_automation/presentation/call_permissions_screen.dart';
import '../../features/call_automation/presentation/call_states_screen.dart';
import '../../features/call_automation/presentation/create_call_automation_screen.dart';
import '../../features/dashboard/domain/dashboard_models.dart';
import '../../features/notifications/presentation/notifications_controller.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/onboarding/presentation/business_profile_setup_screen.dart';
import '../../features/onboarding/presentation/first_time_dashboard_screen.dart';
import '../../features/onboarding/presentation/onboarding_controller.dart';
import '../../features/onboarding/presentation/onboarding_slides_screen.dart';
import '../../features/onboarding/presentation/permissions_intro_screen.dart';
import '../../features/onboarding/presentation/select_channels_screen.dart';
import '../../features/onboarding/presentation/setup_completion_screen.dart';
import '../../features/onboarding/presentation/sms_config_screen.dart';
import '../../features/onboarding/presentation/splash_screen.dart';
import '../../features/onboarding/presentation/welcome_screen.dart';
import '../../features/onboarding/presentation/whatsapp_setup_screen.dart';
import '../../features/profile_settings/presentation/about_adsscope_screen.dart';
import '../../features/profile_settings/presentation/account_deletion_screen.dart';
import '../../features/profile_settings/presentation/account_security_screen.dart';
import '../../features/profile_settings/presentation/android_permissions_checklist_screen.dart';
import '../../features/profile_settings/presentation/app_preferences_screen.dart';
import '../../features/profile_settings/presentation/business_information_screen.dart';
import '../../features/profile_settings/presentation/create_support_ticket_screen.dart';
import '../../features/profile_settings/presentation/edit_profile_screen.dart';
import '../../features/profile_settings/presentation/help_support_screen.dart';
import '../../features/profile_settings/presentation/legal_support_screen.dart';
import '../../features/profile_settings/presentation/notification_settings_screen.dart';
import '../../features/profile_settings/presentation/privacy_settings_screen.dart';
import '../../features/profile_settings/presentation/profile_controller.dart';
import '../../features/shell/main_shell_screen.dart';
import '../../features/sms_automation/domain/sms_models.dart';
import '../../features/sms_automation/presentation/create_sms_automation_screen.dart';
import '../../features/sms_automation/presentation/sim_sms_settings_screen.dart';
import '../../features/sms_automation/presentation/sms_activity_history_screen.dart';
import '../../features/sms_automation/presentation/sms_automation_details_screen.dart';
import '../../features/sms_automation/presentation/sms_automation_list_screen.dart';
import '../../features/sms_automation/presentation/sms_controller.dart';
import '../../features/sms_automation/presentation/sms_dashboard_screen.dart';
import '../../features/sms_automation/presentation/sms_permissions_screen.dart';
import '../../features/sms_automation/presentation/sms_reply_editor_screen.dart';
import '../../features/sms_automation/presentation/sms_states_screen.dart';
import '../../features/subscription/presentation/billing_alerts_screen.dart';
import '../../features/subscription/presentation/invoice_details_screen.dart';
import '../../features/subscription/presentation/payment_checkout_screen.dart';
import '../../features/subscription/presentation/payment_history_screen.dart';
import '../../features/subscription/presentation/plan_comparison_screen.dart';
import '../../features/subscription/presentation/sms_usage_dashboard_screen.dart';
import '../../features/subscription/presentation/subscription_controller.dart';
import '../../features/subscription/presentation/upgrade_confirmation_screen.dart';
import '../../features/whatsapp_automation/domain/whatsapp_models.dart';
import '../../features/whatsapp_automation/presentation/create_whatsapp_automation_screen.dart';
import '../../features/whatsapp_automation/presentation/whatsapp_automation_list_screen.dart';
import '../../features/whatsapp_automation/presentation/whatsapp_connection_screen.dart';
import '../../features/whatsapp_automation/presentation/whatsapp_controller.dart';
import '../../features/whatsapp_automation/presentation/whatsapp_dashboard_screen.dart';
import '../../features/whatsapp_automation/presentation/whatsapp_history_screen.dart';
import '../../features/whatsapp_automation/presentation/whatsapp_reply_editor_screen.dart';
import '../../features/whatsapp_automation/presentation/whatsapp_states_screen.dart';
import '../../features/whatsapp_automation/presentation/whatsapp_templates_screen.dart';
import '../../features/whatsapp_automation/presentation/whatsapp_usage_screen.dart';
import 'app_routes.dart';

/// Central route generator with temporary demo authentication route guard.
abstract final class AppRouter {
  static Route<dynamic> onGenerateRoute(
    RouteSettings settings,
    AuthController authController,
    OnboardingController onboardingController,
    SmsController smsController,
    WhatsappController whatsappController,
    CallController callController,
    UnifiedAutomationsController automationsController,
    ActivityController activityController,
    SubscriptionController subscriptionController,
    ProfileController profileController, {
    NotificationsController? notificationsController,
  }) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => SplashScreen(
            onboardingController: onboardingController,
            authController: authController,
          ),
        );
      case AppRoutes.welcome:
        return PageRouteBuilder<void>(
          settings: settings,
          pageBuilder: (_, _, _) => const WelcomeScreen(),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
          transitionDuration: const Duration(milliseconds: 220),
        );
      case AppRoutes.onboardingSlides:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const OnboardingSlidesScreen(),
        );
      case AppRoutes.onboardingBusinessSetup:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => BusinessProfileSetupScreen(
            controller: onboardingController,
          ),
        );
      case AppRoutes.onboardingSelectChannels:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => SelectChannelsScreen(
            controller: onboardingController,
          ),
        );
      case AppRoutes.onboardingPermissions:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => PermissionsIntroScreen(
            controller: onboardingController,
          ),
        );
      case AppRoutes.onboardingWhatsappSetup:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => WhatsappSetupScreen(
            controller: onboardingController,
          ),
        );
      case AppRoutes.onboardingSmsConfig:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => SmsConfigScreen(
            controller: onboardingController,
          ),
        );
      case AppRoutes.onboardingComplete:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => SetupCompletionScreen(
            controller: onboardingController,
          ),
        );
      case AppRoutes.firstTimeDashboard:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => FirstTimeDashboardScreen(
            controller: onboardingController,
          ),
        );
      case AppRoutes.login:
        return PageRouteBuilder<void>(
          settings: settings,
          pageBuilder: (_, _, _) => LoginScreen(authController: authController),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
          transitionDuration: const Duration(milliseconds: 220),
        );
      case AppRoutes.phoneOtpLogin:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const PhoneOtpLoginScreen(),
        );
      case AppRoutes.register:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => RegistrationScreen(authController: authController),
        );
      case AppRoutes.registrationSuccess:
        final businessName = settings.arguments as String? ?? 'Your Business';
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => RegistrationSuccessScreen(businessName: businessName),
        );
      case AppRoutes.forgotPassword:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => ForgotPasswordScreen(authController: authController),
        );
      case AppRoutes.resetLinkConfirmation:
        final email = settings.arguments as String? ?? '';
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => ResetLinkConfirmationScreen(email: email),
        );
      case AppRoutes.emailVerification:
        final email = settings.arguments as String? ??
            authController.pendingVerificationEmail ??
            '';
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => EmailVerificationScreen(
            authController: authController,
            initialEmail: email,
          ),
        );
      case AppRoutes.mainShell:
        if (!authController.isAuthenticated) {
          return MaterialPageRoute<void>(
            settings: const RouteSettings(name: AppRoutes.login),
            builder: (_) => LoginScreen(authController: authController),
          );
        }
        return PageRouteBuilder<void>(
          settings: settings,
          pageBuilder: (_, _, _) => MainShellScreen(
            authController: authController,
            automationsController: automationsController,
            activityController: activityController,
            subscriptionController: subscriptionController,
            profileController: profileController,
            notificationsController: notificationsController,
          ),
          transitionsBuilder: (_, animation, _, child) =>
              FadeTransition(opacity: animation, child: child),
          transitionDuration: const Duration(milliseconds: 220),
        );
      case AppRoutes.smsDashboard:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => SmsDashboardScreen(controller: smsController),
        );
      case AppRoutes.smsRulesList:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => SmsAutomationListScreen(controller: smsController),
        );
      case AppRoutes.smsCreateRule:
        final arg = settings.arguments;
        final existing = arg is SmsAutomationRule
            ? arg
            : arg is String
                ? smsController.rules
                    .where((r) => r.id == arg || r.name == arg)
                    .firstOrNull
                : null;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => CreateSmsAutomationScreen(
            controller: smsController,
            existingRule: existing,
          ),
        );
      case AppRoutes.smsReplyEditor:
        final initial = settings.arguments as String? ?? '';
        return MaterialPageRoute<String>(
          settings: settings,
          builder: (_) => SmsReplyEditorScreen(initialMessage: initial),
        );
      case AppRoutes.smsRuleDetails:
        final ruleId = settings.arguments as String? ?? '';
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => SmsAutomationDetailsScreen(
            controller: smsController,
            ruleId: ruleId,
          ),
        );
      case AppRoutes.smsPermissions:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => SmsPermissionsScreen(controller: smsController),
        );
      case AppRoutes.smsActivityHistory:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => SmsActivityHistoryScreen(controller: smsController),
        );
      case AppRoutes.smsStates:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SmsStatesScreen(),
        );
      case AppRoutes.simSmsSettings:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => SimSmsSettingsScreen(controller: smsController),
        );
      case AppRoutes.whatsappDashboard:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) =>
              WhatsappDashboardScreen(controller: whatsappController),
        );
      case AppRoutes.whatsappConnection:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) =>
              WhatsappConnectionScreen(controller: whatsappController),
        );
      case AppRoutes.whatsappRulesList:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) =>
              WhatsappAutomationListScreen(controller: whatsappController),
        );
      case AppRoutes.whatsappCreateRule:
        final arg = settings.arguments;
        final existing = arg is WhatsappAutomationRule
            ? arg
            : arg is String
                ? whatsappController.rules
                    .where((r) => r.id == arg || r.name == arg)
                    .firstOrNull
                : null;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => CreateWhatsappAutomationScreen(
            controller: whatsappController,
            existingRule: existing,
          ),
        );
      case AppRoutes.whatsappReplyEditor:
        final initial = settings.arguments as String? ?? '';
        return MaterialPageRoute<String>(
          settings: settings,
          builder: (_) => WhatsappReplyEditorScreen(initialMessage: initial),
        );
      case AppRoutes.whatsappTemplates:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) =>
              WhatsappTemplatesScreen(controller: whatsappController),
        );
      case AppRoutes.whatsappHistory:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) =>
              WhatsappHistoryScreen(controller: whatsappController),
        );
      case AppRoutes.whatsappUsage:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => WhatsappUsageScreen(controller: whatsappController),
        );
      case AppRoutes.whatsappStates:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const WhatsappStatesScreen(),
        );
      case AppRoutes.callDashboard:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => CallDashboardScreen(controller: callController),
        );
      case AppRoutes.callEventTypes:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const CallEventTypesScreen(),
        );
      case AppRoutes.callCreateRule:
        final arg = settings.arguments;
        final existing = arg is CallAutomationRule
            ? arg
            : arg is String
                ? callController.rules
                    .where((r) => r.id == arg || r.name == arg)
                    .firstOrNull
                : null;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => CreateCallAutomationScreen(
            controller: callController,
            initialEventType: arg is CallEventType ? arg : null,
            existingRule: existing,
          ),
        );
      case AppRoutes.callRulesList:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => CallAutomationListScreen(controller: callController),
        );
      case AppRoutes.callRuleDetails:
        final ruleId = settings.arguments as String? ?? '';
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => CallAutomationDetailsScreen(
            controller: callController,
            ruleId: ruleId,
          ),
        );
      case AppRoutes.callPermissions:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => CallPermissionsScreen(controller: callController),
        );
      case AppRoutes.callHistory:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => CallEventHistoryScreen(controller: callController),
        );
      case AppRoutes.callStates:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const CallStatesScreen(),
        );
      case AppRoutes.automationDetails:
        final ruleId = settings.arguments as String? ?? '';
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => AutomationDetailsScreen(
            controller: automationsController,
            ruleId: ruleId,
          ),
        );
      case AppRoutes.automationBuilder:
        final arg = settings.arguments;
        return MaterialPageRoute<bool>(
          settings: settings,
          builder: (_) => AutomationRuleBuilderScreen(
            controller: automationsController,
            existingRule: arg is UnifiedAutomationRule ? arg : null,
            initialChannel: arg is AutomationChannel ? arg : null,
          ),
        );
      case AppRoutes.chooseAutomationType:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const ChooseAutomationTypeScreen(),
        );
      case AppRoutes.activityDetails:
        final eventId = settings.arguments as String? ?? '';
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => ActivityDetailsScreen(
            controller: activityController,
            eventId: eventId,
          ),
        );
      case AppRoutes.automationActivityStates:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AutomationActivityStatesScreen(),
        );
      case AppRoutes.planComparison:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) =>
              PlanComparisonScreen(controller: subscriptionController),
        );
      case AppRoutes.paymentHistory:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) =>
              PaymentHistoryScreen(controller: subscriptionController),
        );
      case AppRoutes.invoiceDetails:
        final invNum = settings.arguments as String? ?? '';
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => InvoiceDetailsScreen(
            controller: subscriptionController,
            invoiceNumber: invNum,
          ),
        );
      case AppRoutes.upgradeConfirmation:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) =>
              UpgradeConfirmationScreen(controller: subscriptionController),
        );
      case AppRoutes.smsUsageDashboard:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) =>
              SmsUsageDashboardScreen(controller: subscriptionController),
        );
      case AppRoutes.paymentCheckout:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) =>
              PaymentCheckoutScreen(controller: subscriptionController),
        );
      case AppRoutes.billingAlerts:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const BillingAlertsScreen(),
        );
      case AppRoutes.editProfile:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => EditProfileScreen(controller: profileController),
        );
      case AppRoutes.businessInfo:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) =>
              BusinessInformationScreen(controller: profileController),
        );
      case AppRoutes.notificationSettings:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) =>
              NotificationSettingsScreen(controller: profileController),
        );
      case AppRoutes.accountSecurity:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => AccountSecurityScreen(
            controller: profileController,
            authController: authController,
          ),
        );
      case AppRoutes.androidPermissions:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) =>
              AndroidPermissionsChecklistScreen(controller: profileController),
        );
      case AppRoutes.helpSupport:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => HelpSupportScreen(controller: profileController),
        );
      case AppRoutes.createSupportTicket:
        final category = settings.arguments as String?;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => CreateSupportTicketScreen(
            controller: profileController,
            initialCategory: category,
          ),
        );
      case AppRoutes.legalSupport:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const LegalSupportScreen(),
        );
      case AppRoutes.privacySettings:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => PrivacySettingsScreen(controller: profileController),
        );
      case AppRoutes.accountDeletion:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => AccountDeletionScreen(controller: profileController),
        );
      case AppRoutes.appPreferences:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => AppPreferencesScreen(controller: profileController),
        );
      case AppRoutes.aboutAdsscope:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (ctx) => AboutAdsscopeScreen(
            onLogoutRequested: () async {
              await notificationsController?.cleanupOnLogout();
              await authController.logout();
              if (!ctx.mounted) return;
              Navigator.of(ctx).pushNamedAndRemoveUntil(
                AppRoutes.login,
                (_) => false,
              );
            },
          ),
        );
      case AppRoutes.channelPlaceholder:
        final channel = settings.arguments as AutomationChannelType? ??
            AutomationChannelType.sms;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => ChannelPlaceholderScreen(channel: channel),
        );
      case AppRoutes.notifications:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => NotificationsScreen(
            controller: notificationsController ?? NotificationsController(),
          ),
        );
      default:
        return MaterialPageRoute<void>(
          settings: const RouteSettings(name: AppRoutes.login),
          builder: (_) => LoginScreen(authController: authController),
        );
    }
  }
}

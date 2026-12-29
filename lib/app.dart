import 'package:flutter/material.dart';

import 'core/config/app_config.dart';
import 'core/router/app_router.dart';
import 'core/router/app_routes.dart';
import 'core/services/supabase_service.dart';
import 'features/activity_history/data/supabase_activity_repository.dart';
import 'features/activity_history/presentation/activity_controller.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/auth_controller.dart';
import 'features/automations/data/supabase_automation_repository.dart';
import 'features/automations/presentation/unified_automations_controller.dart';
import 'features/call_automation/data/method_channel_android_call_service.dart';
import 'features/call_automation/data/supabase_call_repository.dart';
import 'features/call_automation/presentation/call_controller.dart';
import 'features/notifications/data/push_notification_service.dart';
import 'features/notifications/data/supabase_notification_repository.dart';
import 'features/notifications/presentation/notifications_controller.dart';
import 'features/onboarding/presentation/onboarding_controller.dart';
import 'features/profile_settings/data/supabase_profile_repository.dart';
import 'features/profile_settings/presentation/profile_controller.dart';
import 'features/sms_automation/data/method_channel_android_sms_service.dart';
import 'features/sms_automation/data/sms_sender.dart';
import 'features/sms_automation/data/supabase_sms_repository.dart';
import 'features/sms_automation/presentation/sms_controller.dart';
import 'features/subscription/data/supabase_subscription_repository.dart';
import 'features/subscription/presentation/subscription_controller.dart';
import 'features/whatsapp_automation/data/supabase_whatsapp_repository.dart';
import 'features/whatsapp_automation/presentation/whatsapp_controller.dart';
import 'theme/app_theme.dart';

/// Root application widget for Adsscope.
class AdsscopeApp extends StatefulWidget {
  const AdsscopeApp({
    super.key,
    this.authController,
    this.onboardingController,
    this.smsController,
    this.whatsappController,
    this.callController,
    this.automationsController,
    this.activityController,
    this.subscriptionController,
    this.profileController,
    this.notificationsController,
  });

  final AuthController? authController;
  final OnboardingController? onboardingController;
  final SmsController? smsController;
  final WhatsappController? whatsappController;
  final CallController? callController;
  final UnifiedAutomationsController? automationsController;
  final ActivityController? activityController;
  final SubscriptionController? subscriptionController;
  final ProfileController? profileController;
  final NotificationsController? notificationsController;

  @override
  State<AdsscopeApp> createState() => _AdsscopeAppState();
}

class _AdsscopeAppState extends State<AdsscopeApp> {
  late final AuthController _authController;
  late final OnboardingController _onboardingController;
  late final SmsController _smsController;
  late final WhatsappController _whatsappController;
  late final CallController _callController;
  late final UnifiedAutomationsController _automationsController;
  late final ActivityController _activityController;
  late final SubscriptionController _subscriptionController;
  late final ProfileController _profileController;
  late final NotificationsController _notificationsController;
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  late final bool _ownsAuth;
  late final bool _ownsOnboarding;
  late final bool _ownsSms;
  late final bool _ownsWhatsapp;
  late final bool _ownsCall;
  late final bool _ownsAutomations;
  late final bool _ownsActivity;
  late final bool _ownsSubscription;
  late final bool _ownsProfile;
  late final bool _ownsNotifications;
  bool _wasAuthenticated = false;

  @override
  void initState() {
    super.initState();
    _ownsAuth = widget.authController == null;
    _ownsOnboarding = widget.onboardingController == null;
    _ownsSms = widget.smsController == null;
    _ownsWhatsapp = widget.whatsappController == null;
    _ownsCall = widget.callController == null;
    _ownsAutomations = widget.automationsController == null;
    _ownsActivity = widget.activityController == null;
    _ownsSubscription = widget.subscriptionController == null;
    _ownsProfile = widget.profileController == null;
    _ownsNotifications = widget.notificationsController == null;

    _authController = widget.authController ??
        AuthController(
          authService:
              SupabaseService.isInitialized ? SupabaseAuthRepository() : null,
        );
    _onboardingController =
        widget.onboardingController ?? OnboardingController();
    final androidSmsService = SupabaseService.isInitialized
        ? MethodChannelAndroidSmsService()
        : null;
    _smsController = widget.smsController ??
        SmsController(
          repository:
              SupabaseService.isInitialized ? SupabaseSmsRepository() : null,
          androidSmsService: androidSmsService,
          smsSender: androidSmsService != null
              ? DeviceSimSmsSender(androidSmsService)
              : null,
        );
    _whatsappController = widget.whatsappController ??
        WhatsappController(
          repository: SupabaseService.isInitialized
              ? SupabaseWhatsappRepository()
              : null,
        );
    _callController = widget.callController ??
        CallController(
          repository:
              SupabaseService.isInitialized ? SupabaseCallRepository() : null,
          androidCallService: SupabaseService.isInitialized
              ? MethodChannelAndroidCallService()
              : null,
          smsSender: androidSmsService != null
              ? DeviceSimSmsSender(androidSmsService)
              : null,
        );
    _automationsController = widget.automationsController ??
        UnifiedAutomationsController(
          repository: SupabaseService.isInitialized
              ? SupabaseAutomationRepository()
              : null,
        );
    _activityController = widget.activityController ??
        ActivityController(
          repository: SupabaseService.isInitialized
              ? SupabaseActivityRepository()
              : null,
        );
    _subscriptionController = widget.subscriptionController ??
        SubscriptionController(
          repository: SupabaseService.isInitialized
              ? SupabaseSubscriptionRepository()
              : null,
        );
    _profileController = widget.profileController ??
        ProfileController(
          repository: SupabaseService.isInitialized
              ? SupabaseProfileRepository()
              : null,
        );
    _notificationsController = widget.notificationsController ??
        NotificationsController(
          repository: SupabaseService.isInitialized
              ? SupabaseNotificationRepository()
              : null,
          pushService: SupabaseService.isInitialized
              ? MethodChannelPushNotificationService()
              : null,
        );
    _wasAuthenticated = _authController.isAuthenticated;
    _authController.addListener(_onAuthChanged);
    if (_wasAuthenticated) {
      _notificationsController.load();
      _notificationsController.initializePush(
        onNavigate: (route) => _navigatorKey.currentState?.pushNamed(route),
      );
    }
  }

  void _onAuthChanged() {
    final isAuthenticated = _authController.isAuthenticated;
    if (isAuthenticated && !_wasAuthenticated) {
      _wasAuthenticated = true;
      _notificationsController.load();
      _notificationsController.initializePush(
        onNavigate: (route) => _navigatorKey.currentState?.pushNamed(route),
      );
    } else if (!isAuthenticated && _wasAuthenticated) {
      _wasAuthenticated = false;
      _notificationsController.cleanupOnLogout();
    }
  }

  @override
  void dispose() {
    _authController.removeListener(_onAuthChanged);
    if (_ownsAuth) _authController.dispose();
    if (_ownsOnboarding) _onboardingController.dispose();
    if (_ownsSms) _smsController.dispose();
    if (_ownsWhatsapp) _whatsappController.dispose();
    if (_ownsCall) _callController.dispose();
    if (_ownsAutomations) _automationsController.dispose();
    if (_ownsActivity) _activityController.dispose();
    if (_ownsSubscription) _subscriptionController.dispose();
    if (_ownsProfile) _profileController.dispose();
    if (_ownsNotifications) _notificationsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: (settings) => AppRouter.onGenerateRoute(
        settings,
        _authController,
        _onboardingController,
        _smsController,
        _whatsappController,
        _callController,
        _automationsController,
        _activityController,
        _subscriptionController,
        _profileController,
        notificationsController: _notificationsController,
      ),
    );
  }
}

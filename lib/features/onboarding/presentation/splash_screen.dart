import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/config/app_config.dart';
import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/app_loading_indicator.dart';
import '../../auth/presentation/auth_controller.dart';

import 'onboarding_controller.dart';

/// Initial splash screen displaying the Adsscope brand mark, tagline,
/// and subtle loading animation before routing to MainShell, Login, or Welcome.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.onboardingController,
    this.authController,
  });

  final OnboardingController onboardingController;
  final AuthController? authController;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );
    _scaleAnimation = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );

    _controller.forward();

    _navigationTimer = Timer(AppConfig.splashDuration, () async {
      final hasSession =
          await widget.authController?.restoreSession() ?? false;
      if (!mounted) return;
      if (hasSession) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.mainShell);
        return;
      }
      final completed =
          await widget.onboardingController.hasCompletedOnboarding();
      if (!mounted) return;
      Navigator.of(context).pushReplacementNamed(
        completed ? AppRoutes.login : AppRoutes.welcome,
      );
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.primary, AppColors.secondary],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.35),
                            blurRadius: 24,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.bolt_rounded,
                        color: AppColors.textPrimary,
                        size: 42,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      AppConfig.appName,
                      style: textTheme.displaySmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      AppConfig.appTagline,
                      style: textTheme.bodyLarge?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xxl),
                    const AppLoadingIndicator(size: 24),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

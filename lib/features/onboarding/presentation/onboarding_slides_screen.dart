import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../domain/onboarding_models.dart';

/// 3-slide feature introduction carousel (Stitch 10.3).
class OnboardingSlidesScreen extends StatefulWidget {
  const OnboardingSlidesScreen({super.key});

  @override
  State<OnboardingSlidesScreen> createState() => _OnboardingSlidesScreenState();
}

class _OnboardingSlidesScreenState extends State<OnboardingSlidesScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  static const List<OnboardingSlideData> _slides = [
    OnboardingSlideData(
      title: 'Automatic SMS Replies',
      description:
          'Respond to customer text messages immediately with keyword rules, business hours, and custom templates.',
      badgeLabel: 'SMS Channel',
    ),
    OnboardingSlideData(
      title: 'WhatsApp Business Platform',
      description:
          'Connect your official WhatsApp Business account to send approved templates and instant inquiry replies.',
      badgeLabel: 'WhatsApp API',
    ),
    OnboardingSlideData(
      title: 'Smart Call Follow-Ups',
      description:
          'Detect missed or unanswered customer calls on Android and trigger helpful follow-up messages automatically.',
      badgeLabel: 'Call Events',
    ),
  ];

  static const List<IconData> _slideIcons = [
    Icons.sms_outlined,
    Icons.chat_bubble_outline_rounded,
    Icons.phone_callback_outlined,
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    } else {
      Navigator.of(context).pushNamed(AppRoutes.onboardingBusinessSetup);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isLast = _currentPage == _slides.length - 1;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('How Adsscope Works'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context)
                  .pushNamed(AppRoutes.onboardingBusinessSetup);
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.secondary),
            child: const Text('Skip'),
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveBody(
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (index) =>
                      setState(() => _currentPage = index),
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return Center(
                      child: SingleChildScrollView(
                        child: AppCard(
                          padding: const EdgeInsets.all(AppSpacing.xl),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 84,
                              height: 84,
                              decoration: BoxDecoration(
                                color: AppColors.primaryContainer,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.primary.withValues(alpha: 0.4),
                                ),
                              ),
                              child: Icon(
                                _slideIcons[index],
                                color: AppColors.onPrimaryContainer,
                                size: 40,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            StatusBadge(
                              label: slide.badgeLabel,
                              variant: StatusBadgeVariant.secondary,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              slide.title,
                              style: textTheme.headlineSmall,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              slide.description,
                              style: textTheme.bodyMedium?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (index) {
                  final active = index == _currentPage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active ? AppColors.primary : AppColors.border,
                      borderRadius:
                          BorderRadius.circular(AppSpacing.radiusFull),
                    ),
                  );
                }),
              ),
              const SizedBox(height: AppSpacing.xl),
              AppPrimaryButton(
                label: isLast ? 'Set Up Business' : 'Next',
                icon: Icons.arrow_forward_rounded,
                onPressed: _next,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

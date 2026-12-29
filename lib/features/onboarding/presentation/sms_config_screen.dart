import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/utils/form_validators.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import 'onboarding_controller.dart';
import 'widgets/onboarding_step_header.dart';

/// Step 5 of setup wizard: configure default SMS auto-reply (Stitch 10.8).
class SmsConfigScreen extends StatefulWidget {
  const SmsConfigScreen({
    super.key,
    required this.controller,
  });

  final OnboardingController controller;

  @override
  State<SmsConfigScreen> createState() => _SmsConfigScreenState();
}

class _SmsConfigScreenState extends State<SmsConfigScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _replyController;

  @override
  void initState() {
    super.initState();
    _replyController = TextEditingController(
      text: widget.controller.smsWelcomeReply,
    );
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    if (!_formKey.currentState!.validate()) return;
    widget.controller.updateSmsConfig(_replyController.text);
    await widget.controller.completeSetup();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
      AppRoutes.onboardingComplete,
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final previewText = _replyController.text.trim();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('SMS Configuration')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveBody(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const OnboardingStepHeader(
                    currentStep: 5,
                    totalSteps: 5,
                    title: 'Configure SMS Automation',
                    subtitle:
                        'Set a default auto-reply message for incoming SMS and missed calls.',
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppCard(
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('SMS Service Status', style: textTheme.bodySmall),
                            StatusBadge(
                              label: widget.controller.smsConfigured
                                  ? 'Configured'
                                  : 'Ready to Configure',
                              variant: widget.controller.smsConfigured
                                  ? StatusBadgeVariant.success
                                  : StatusBadgeVariant.secondary,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Monthly SMS Allowance',
                              style: textTheme.bodySmall,
                            ),
                            Text(
                              '500 SMS (Sample)',
                              style: textTheme.labelMedium?.copyWith(
                                color: AppColors.secondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppTextField(
                          controller: _replyController,
                          label: 'Default Auto-Reply Template',
                          hintText:
                              'Thanks for reaching out! We will reply shortly.',
                          maxLines: 4,
                          onChanged: (_) => setState(() {}),
                          validator: (value) => FormValidators.validateRequired(
                            value,
                            fieldName: 'Auto-reply template',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text('Message Preview', style: textTheme.labelLarge),
                        const SizedBox(height: AppSpacing.sm),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusMd),
                          ),
                          child: Text(
                            previewText.isEmpty
                                ? 'Your SMS reply preview will appear here...'
                                : previewText,
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Preview only — no real SMS messages are sent during onboarding.',
                          style: textTheme.bodySmall,
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        AppPrimaryButton(
                          label: 'Complete Setup',
                          icon: Icons.check_rounded,
                          onPressed: _finish,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/utils/form_validators.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../domain/onboarding_models.dart';
import 'onboarding_controller.dart';
import 'widgets/onboarding_step_header.dart';

/// Step 1 of setup wizard: capture business profile details (Stitch 10.4).
class BusinessProfileSetupScreen extends StatefulWidget {
  const BusinessProfileSetupScreen({
    super.key,
    required this.controller,
  });

  final OnboardingController controller;

  @override
  State<BusinessProfileSetupScreen> createState() =>
      _BusinessProfileSetupScreenState();
}

class _BusinessProfileSetupScreenState
    extends State<BusinessProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late String _category;
  bool _hasSubmitted = false;

  static const List<String> _categories = [
    'Retail & Shop',
    'Services & Repair',
    'Clinic & Healthcare',
    'Education & Coaching',
    'Real Estate',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    final profile = widget.controller.businessProfile;
    _nameController = TextEditingController(text: profile.businessName);
    _emailController = TextEditingController(text: profile.businessEmail);
    _phoneController = TextEditingController(text: profile.businessPhone);
    _addressController = TextEditingController(text: profile.businessAddress);
    _category = _categories.contains(profile.category)
        ? profile.category
        : _categories.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _continue() {
    setState(() => _hasSubmitted = true);
    if (!_formKey.currentState!.validate()) return;

    widget.controller.updateBusinessProfile(
      OnboardingBusinessProfile(
        businessName: _nameController.text.trim(),
        businessEmail: _emailController.text.trim(),
        businessPhone: _phoneController.text.trim(),
        businessAddress: _addressController.text.trim(),
        category: _category,
      ),
    );
    Navigator.of(context).pushNamed(AppRoutes.onboardingSelectChannels);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Business Setup')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveBody(
            child: Form(
              key: _formKey,
              autovalidateMode: _hasSubmitted
                  ? AutovalidateMode.onUserInteraction
                  : AutovalidateMode.disabled,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const OnboardingStepHeader(
                    currentStep: 1,
                    totalSteps: 5,
                    title: 'Set Up Your Business',
                    subtitle:
                        'Personalize your automated replies with your business identity.',
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppTextField(
                          controller: _nameController,
                          label: 'Business Name',
                          hintText: 'e.g., Sharma Electronics',
                          prefixIcon: Icons.storefront_outlined,
                          textInputAction: TextInputAction.next,
                          validator: FormValidators.validateBusinessName,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        AppTextField(
                          controller: _emailController,
                          label: 'Business Email',
                          hintText: 'owner@business.in',
                          prefixIcon: Icons.email_outlined,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          validator: FormValidators.validateEmail,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        AppTextField(
                          controller: _phoneController,
                          label: 'Business Phone',
                          hintText: '+91 98765 43210',
                          prefixIcon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          validator: FormValidators.validateMobileNumber,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          'Business Category',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        DropdownButtonFormField<String>(
                          initialValue: _category,
                          dropdownColor: AppColors.surfaceElevated,
                          items: _categories
                              .map(
                                (cat) => DropdownMenuItem(
                                  value: cat,
                                  child: Text(cat),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _category = value);
                            }
                          },
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        AppTextField(
                          controller: _addressController,
                          label: 'Business Address (Optional)',
                          hintText: 'Shop / Street, City, State',
                          prefixIcon: Icons.location_on_outlined,
                          textInputAction: TextInputAction.done,
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        AppPrimaryButton(
                          label: 'Continue',
                          icon: Icons.arrow_forward_rounded,
                          onPressed: _continue,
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

import 'package:flutter/material.dart';

import '../../../core/utils/form_validators.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import 'profile_controller.dart';

/// Business Settings screen faithful to Stitch 9.2_business_information.
class BusinessInformationScreen extends StatefulWidget {
  const BusinessInformationScreen({
    super.key,
    required this.controller,
  });

  final ProfileController controller;

  @override
  State<BusinessInformationScreen> createState() =>
      _BusinessInformationScreenState();
}

class _BusinessInformationScreenState extends State<BusinessInformationScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  late final TextEditingController _cityController;
  late final TextEditingController _stateController;
  late final TextEditingController _pinController;
  late final TextEditingController _countryController;
  late final TextEditingController _websiteController;
  late final TextEditingController _hoursController;
  late final TextEditingController _signatureController;
  late String _category;
  late String _timeZone;
  bool _isDirty = false;

  static const _categories = [
    'Retail & Shop',
    'Services & Repair',
    'Clinic & Healthcare',
    'Real Estate',
    'Other',
  ];

  static const _timeZones = [
    'India Standard Time (IST · UTC+05:30)',
    'UTC (Coordinated Universal Time)',
    'Gulf Standard Time (GST · UTC+04:00)',
  ];

  @override
  void initState() {
    super.initState();
    widget.controller.clearError();
    final b = widget.controller.businessSettings;
    _nameController = TextEditingController(text: b?.businessName ?? '');
    _emailController = TextEditingController(text: b?.contactEmail ?? '');
    _phoneController = TextEditingController(text: b?.contactPhone ?? '');
    _addressController = TextEditingController(text: b?.address ?? '');
    _cityController = TextEditingController(text: b?.city ?? '');
    _stateController = TextEditingController(text: b?.state ?? '');
    _pinController = TextEditingController(text: b?.pinCode ?? '');
    _countryController = TextEditingController(
      text: (b?.country.isNotEmpty ?? false) ? b!.country : 'India',
    );
    _websiteController = TextEditingController(text: b?.website ?? '');
    _hoursController = TextEditingController(text: b?.workingHours ?? '');
    _signatureController =
        TextEditingController(text: b?.defaultSignature ?? '');
    _category = _categories.contains(b?.businessCategory)
        ? b!.businessCategory
        : _categories.first;
    _timeZone = _timeZones.contains(b?.timeZone)
        ? b!.timeZone
        : _timeZones.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pinController.dispose();
    _countryController.dispose();
    _websiteController.dispose();
    _hoursController.dispose();
    _signatureController.dispose();
    super.dispose();
  }

  void _markDirty([String? _]) {
    if (!_isDirty) {
      setState(() => _isDirty = true);
    }
  }

  String? _validateOptionalPin(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (!RegExp(r'^[0-9]{6}$').hasMatch(trimmed)) {
      return 'Enter a valid 6-digit PIN code.';
    }
    return null;
  }

  Future<void> _handleCancel() async {
    if (!_isDirty) {
      Navigator.of(context).pop();
      return;
    }
    final discard = await showAppConfirmationDialog(
      context,
      title: 'Discard Unsaved Changes?',
      message: 'You have unsaved business settings. Leave without saving?',
      confirmLabel: 'Discard',
      isDestructive: true,
    );
    if (discard && mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final current = widget.controller.businessSettings;
    if (current == null) return;

    final ok = await widget.controller.saveBusinessSettings(
      current.copyWith(
        businessName: _nameController.text.trim(),
        businessCategory: _category,
        contactEmail: _emailController.text.trim(),
        contactPhone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        city: _cityController.text.trim(),
        state: _stateController.text.trim(),
        pinCode: _pinController.text.trim(),
        country: _countryController.text.trim(),
        website: _websiteController.text.trim(),
        workingHours: _hoursController.text.trim(),
        timeZone: _timeZone,
        defaultSignature: _signatureController.text.trim(),
      ),
    );
    if (!mounted) return;
    if (ok) {
      setState(() => _isDirty = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Business settings saved successfully.')),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final isSaving = widget.controller.isSaving;
        final error = widget.controller.errorMessage;

        return PopScope(
          canPop: !_isDirty && !isSaving,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop || isSaving) return;
            await _handleCancel();
          },
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(title: const Text('Business Settings')),
            body: SafeArea(
              child: SingleChildScrollView(
                child: ResponsiveBody(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppCard(
                          child: Row(
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  color: AppColors.primaryContainer,
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusMd,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.storefront_outlined,
                                  color: AppColors.onPrimaryContainer,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Business Profile',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    Text(
                                      'Shown on WhatsApp & SMS previews',
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        if (error != null) ...[
                          AppCard(
                            backgroundColor: AppColors.errorContainer,
                            borderColor: AppColors.error.withValues(alpha: 0.4),
                            child: Text(
                              error,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: AppColors.onErrorContainer),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppTextField(
                                controller: _nameController,
                                label: 'Business Name',
                                enabled: !isSaving,
                                onChanged: _markDirty,
                                validator: FormValidators.validateBusinessName,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              Text(
                                'Business Category',
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              DropdownButtonFormField<String>(
                                initialValue: _category,
                                isExpanded: true,
                                dropdownColor: AppColors.surfaceElevated,
                                items: _categories
                                    .map(
                                      (c) => DropdownMenuItem(
                                        value: c,
                                        child: Text(
                                          c,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: isSaving
                                    ? null
                                    : (v) {
                                        if (v != null) {
                                          setState(() {
                                            _category = v;
                                            _isDirty = true;
                                          });
                                        }
                                      },
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              AppTextField(
                                controller: _emailController,
                                label: 'Business Email',
                                enabled: !isSaving,
                                onChanged: _markDirty,
                                keyboardType: TextInputType.emailAddress,
                                validator: FormValidators.validateEmail,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              AppTextField(
                                controller: _phoneController,
                                label: 'Business Mobile Number',
                                enabled: !isSaving,
                                onChanged: _markDirty,
                                keyboardType: TextInputType.phone,
                                validator: FormValidators.validateMobileNumber,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              AppTextField(
                                controller: _addressController,
                                label: 'Business Address',
                                enabled: !isSaving,
                                onChanged: _markDirty,
                                maxLines: 2,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              Row(
                                children: [
                                  Expanded(
                                    child: AppTextField(
                                      controller: _cityController,
                                      label: 'City',
                                      enabled: !isSaving,
                                      onChanged: _markDirty,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: AppTextField(
                                      controller: _stateController,
                                      label: 'State',
                                      enabled: !isSaving,
                                      onChanged: _markDirty,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              Row(
                                children: [
                                  Expanded(
                                    child: AppTextField(
                                      controller: _pinController,
                                      label: 'PIN Code',
                                      hintText: '411001',
                                      enabled: !isSaving,
                                      onChanged: _markDirty,
                                      keyboardType: TextInputType.number,
                                      validator: _validateOptionalPin,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  Expanded(
                                    child: AppTextField(
                                      controller: _countryController,
                                      label: 'Country',
                                      enabled: !isSaving,
                                      onChanged: _markDirty,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              AppTextField(
                                controller: _websiteController,
                                label: 'Website (Optional)',
                                hintText: 'https://yourbusiness.in',
                                enabled: !isSaving,
                                onChanged: _markDirty,
                                keyboardType: TextInputType.url,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              AppTextField(
                                controller: _hoursController,
                                label: 'Working Hours',
                                hintText: '10:00 AM – 8:30 PM',
                                enabled: !isSaving,
                                onChanged: _markDirty,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              Text(
                                'Time Zone',
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              DropdownButtonFormField<String>(
                                initialValue: _timeZone,
                                isExpanded: true,
                                dropdownColor: AppColors.surfaceElevated,
                                items: _timeZones
                                    .map(
                                      (tz) => DropdownMenuItem(
                                        value: tz,
                                        child: Text(
                                          tz,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: isSaving
                                    ? null
                                    : (v) {
                                        if (v != null) {
                                          setState(() {
                                            _timeZone = v;
                                            _isDirty = true;
                                          });
                                        }
                                      },
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              AppTextField(
                                controller: _signatureController,
                                label: 'Default Auto-Reply Signature',
                                hintText: '— Team Sharma Electronics',
                                enabled: !isSaving,
                                onChanged: _markDirty,
                              ),
                              const SizedBox(height: AppSpacing.xl),
                              AppPrimaryButton(
                                label: 'Save Business Settings',
                                isLoading: isSaving,
                                onPressed: _save,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              AppSecondaryButton(
                                label: 'Cancel',
                                onPressed: isSaving ? null : _handleCancel,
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
          ),
        );
      },
    );
  }
}

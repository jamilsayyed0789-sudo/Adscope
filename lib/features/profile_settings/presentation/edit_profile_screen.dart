import 'package:flutter/material.dart';

import '../../../core/utils/form_validators.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import 'profile_controller.dart';

/// Edit Profile screen faithful to Stitch 9.2_edit_profile.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({
    super.key,
    required this.controller,
  });

  final ProfileController controller;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _mobileController;
  late final TextEditingController _businessController;
  late final TextEditingController _addressController;
  late final TextEditingController _avatarUrlController;
  late String _category;
  bool _isDirty = false;

  static const _categories = [
    'Retail & Shop',
    'Services & Repair',
    'Clinic & Healthcare',
    'Real Estate',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    widget.controller.clearError();
    final p = widget.controller.profile;
    _nameController = TextEditingController(text: p?.fullName ?? '');
    _emailController = TextEditingController(text: p?.email ?? '');
    _mobileController = TextEditingController(text: p?.mobileNumber ?? '');
    _businessController = TextEditingController(text: p?.businessName ?? '');
    _addressController = TextEditingController(text: p?.businessAddress ?? '');
    _avatarUrlController = TextEditingController(text: p?.avatarUrl ?? '');
    _category = _categories.contains(p?.businessCategory)
        ? p!.businessCategory
        : _categories.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _businessController.dispose();
    _addressController.dispose();
    _avatarUrlController.dispose();
    super.dispose();
  }

  void _markDirty([String? _]) {
    if (!_isDirty) {
      setState(() => _isDirty = true);
    }
  }

  Future<void> _handleCancel() async {
    if (!_isDirty) {
      Navigator.of(context).pop();
      return;
    }
    final discard = await showAppConfirmationDialog(
      context,
      title: 'Discard Unsaved Changes?',
      message: 'You have unsaved profile edits. Leave without saving?',
      confirmLabel: 'Discard',
      isDestructive: true,
    );
    if (discard && mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final current = widget.controller.profile;
    if (current == null) return;

    final ok = await widget.controller.saveProfile(
      current.copyWith(
        fullName: _nameController.text.trim(),
        mobileNumber: _mobileController.text.trim(),
        businessName: _businessController.text.trim(),
        businessCategory: _category,
        businessAddress: _addressController.text.trim(),
        avatarUrl: _avatarUrlController.text.trim(),
      ),
    );
    if (!mounted) return;
    if (ok) {
      setState(() => _isDirty = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully.')),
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
        final profile = widget.controller.profile;

        return PopScope(
          canPop: !_isDirty && !isSaving,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop || isSaving) return;
            await _handleCancel();
          },
          child: Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(title: const Text('Edit Profile')),
            body: SafeArea(
              child: SingleChildScrollView(
                child: ResponsiveBody(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Column(
                            children: [
                              Container(
                                width: 84,
                                height: 84,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.primary,
                                    width: 2,
                                  ),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Image.asset(
                                  'assets/images/profile_avatar.webp',
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => const Icon(
                                    Icons.person_outline_rounded,
                                    size: 40,
                                  ),
                                ),
                              ),
                              if (profile != null) ...[
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  'Member since ${profile.accountCreatedLabel}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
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
                                label: 'Full Name',
                                enabled: !isSaving,
                                onChanged: _markDirty,
                                validator: FormValidators.validateFullName,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              AppTextField(
                                controller: _emailController,
                                label: 'Email Address (Verified · Read-Only)',
                                enabled: false,
                                keyboardType: TextInputType.emailAddress,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              AppTextField(
                                controller: _mobileController,
                                label: 'Mobile Number',
                                enabled: !isSaving,
                                onChanged: _markDirty,
                                keyboardType: TextInputType.phone,
                                validator: FormValidators.validateMobileNumber,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              AppTextField(
                                controller: _avatarUrlController,
                                label: 'Profile Photo URL (Optional)',
                                hintText: 'https://...',
                                enabled: !isSaving,
                                onChanged: _markDirty,
                                keyboardType: TextInputType.url,
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              AppTextField(
                                controller: _businessController,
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
                                controller: _addressController,
                                label: 'Business Address',
                                enabled: !isSaving,
                                onChanged: _markDirty,
                                maxLines: 2,
                              ),
                              const SizedBox(height: AppSpacing.xl),
                              AppPrimaryButton(
                                label: 'Save Changes',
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

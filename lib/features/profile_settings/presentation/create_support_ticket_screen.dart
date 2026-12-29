import 'package:flutter/material.dart';

import '../../../core/utils/form_validators.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../domain/profile_models.dart';
import 'profile_controller.dart';

/// Create Support Ticket screen faithful to Stitch 9.7_create_support_ticket.
class CreateSupportTicketScreen extends StatefulWidget {
  const CreateSupportTicketScreen({
    super.key,
    required this.controller,
    this.initialCategory,
  });

  final ProfileController controller;
  final String? initialCategory;

  @override
  State<CreateSupportTicketScreen> createState() =>
      _CreateSupportTicketScreenState();
}

class _CreateSupportTicketScreenState extends State<CreateSupportTicketScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _descriptionController = TextEditingController();
  late String _category;
  String? _attachmentName;

  static const _categories = [
    'SMS Automation',
    'WhatsApp',
    'Calls',
    'Billing',
    'Bug Report',
  ];

  @override
  void initState() {
    super.initState();
    _category = _categories.contains(widget.initialCategory)
        ? widget.initialCategory!
        : _categories.first;
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    widget.controller.submitSupportTicket(
      SupportTicketDraft(
        subject: _subjectController.text.trim(),
        category: _category,
        description: _descriptionController.text.trim(),
        attachmentName: _attachmentName,
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Support ticket recorded (local demo mode).'),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Create Support Ticket')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveBody(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppTextField(
                          controller: _subjectController,
                          label: 'Subject',
                          hintText: 'Briefly summarize your issue',
                          validator: (v) => FormValidators.validateRequired(
                            v,
                            fieldName: 'Subject',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          'Category',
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
                          onChanged: (v) {
                            if (v != null) setState(() => _category = v);
                          },
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        AppTextField(
                          controller: _descriptionController,
                          label: 'Description',
                          hintText: 'Describe the issue and steps to reproduce',
                          maxLines: 5,
                          validator: (v) => FormValidators.validateRequired(
                            v,
                            fieldName: 'Description',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        AppSecondaryButton(
                          label: _attachmentName == null
                              ? 'Attach Screenshot (Optional)'
                              : 'Attached: $_attachmentName',
                          icon: Icons.attach_file_rounded,
                          onPressed: () {
                            setState(() {
                              _attachmentName = _attachmentName == null
                                  ? 'screenshot_demo.png'
                                  : null;
                            });
                          },
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        AppPrimaryButton(
                          label: 'Submit Ticket',
                          icon: Icons.send_outlined,
                          onPressed: _submit,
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

import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/utils/form_validators.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../domain/whatsapp_models.dart';
import 'whatsapp_controller.dart';

/// Create or edit a WhatsApp automation rule (Stitch 4.3).
class CreateWhatsappAutomationScreen extends StatefulWidget {
  const CreateWhatsappAutomationScreen({
    super.key,
    required this.controller,
    this.existingRule,
  });

  final WhatsappController controller;
  final WhatsappAutomationRule? existingRule;

  @override
  State<CreateWhatsappAutomationScreen> createState() =>
      _CreateWhatsappAutomationScreenState();
}

class _CreateWhatsappAutomationScreenState
    extends State<CreateWhatsappAutomationScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  late final TextEditingController _keywordController;
  late final TextEditingController _replyController;
  late WhatsappTriggerType _triggerType;
  String? _selectedTemplate;

  bool get _isEditing => widget.existingRule != null;

  @override
  void initState() {
    super.initState();
    final rule = widget.existingRule;
    _nameController = TextEditingController(text: rule?.name ?? '');
    _descController = TextEditingController(text: rule?.description ?? '');
    _keywordController = TextEditingController(text: rule?.keyword ?? '');
    _replyController = TextEditingController(
      text: rule?.replyText ??
          'Namaste! Thanks for contacting Sharma Electronics on WhatsApp.',
    );
    _triggerType = rule?.triggerType ?? WhatsappTriggerType.incomingMessage;
    _selectedTemplate = rule?.templateName;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _keywordController.dispose();
    _replyController.dispose();
    super.dispose();
  }

  Future<void> _openReplyEditor() async {
    final result = await Navigator.of(context).pushNamed(
      AppRoutes.whatsappReplyEditor,
      arguments: _replyController.text,
    );
    if (result is String && mounted) {
      setState(() => _replyController.text = result);
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final existing = widget.existingRule;
    final rule = WhatsappAutomationRule(
      id: existing?.id ?? 'wa-${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      description: _descController.text.trim(),
      triggerType: _triggerType,
      keyword: _keywordController.text.trim(),
      templateName: _selectedTemplate,
      replyText: _replyController.text.trim(),
      isActive: existing?.isActive ?? true,
      repliesCount: existing?.repliesCount ?? 0,
    );
    widget.controller.saveRule(rule);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final approvedTemplates = widget.controller.templates
        .where((t) => t.status == WhatsappTemplateStatus.approved)
        .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Automation' : 'Create Automation'),
      ),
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
                          controller: _nameController,
                          label: 'Automation Name',
                          hintText: 'e.g., Welcome Message',
                          validator: (v) => FormValidators.validateRequired(
                            v,
                            fieldName: 'Automation name',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        AppTextField(
                          controller: _descController,
                          label: 'Description',
                          hintText: 'Describe when this reply should trigger',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const SectionHeading(
                    title: 'Trigger Type',
                    subtitle: '24-hour customer service window applies',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      ChoiceChip(
                        label: const Text('Incoming Message'),
                        selected:
                            _triggerType == WhatsappTriggerType.incomingMessage,
                        onSelected: (_) => setState(
                          () =>
                              _triggerType = WhatsappTriggerType.incomingMessage,
                        ),
                      ),
                      ChoiceChip(
                        label: const Text('Keyword Match'),
                        selected:
                            _triggerType == WhatsappTriggerType.keywordMatch,
                        onSelected: (_) => setState(
                          () => _triggerType = WhatsappTriggerType.keywordMatch,
                        ),
                      ),
                      ChoiceChip(
                        label: const Text('Business Hours'),
                        selected:
                            _triggerType == WhatsappTriggerType.businessHours,
                        onSelected: (_) => setState(
                          () =>
                              _triggerType = WhatsappTriggerType.businessHours,
                        ),
                      ),
                    ],
                  ),
                  if (_triggerType == WhatsappTriggerType.keywordMatch) ...[
                    const SizedBox(height: AppSpacing.lg),
                    AppCard(
                      child: AppTextField(
                        controller: _keywordController,
                        label: 'Keyword',
                        hintText: 'e.g., PRICE, ORDER',
                        validator: (v) => FormValidators.validateRequired(
                          v,
                          fieldName: 'Keyword',
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Approved Template (Optional)',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        DropdownButtonFormField<String?>(
                          initialValue: approvedTemplates
                                  .any((t) => t.name == _selectedTemplate)
                              ? _selectedTemplate
                              : null,
                          isExpanded: true,
                          dropdownColor: AppColors.surfaceElevated,
                          items: [
                            const DropdownMenuItem<String?>(
                              value: null,
                              child: Text(
                                'None (24h service window reply)',
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            ...approvedTemplates.map(
                              (t) => DropdownMenuItem<String?>(
                                value: t.name,
                                child: Text(
                                  '${t.name} (${t.categoryLabel})',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                          onChanged: (v) =>
                              setState(() => _selectedTemplate = v),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Reply Message',
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                            ),
                            Flexible(
                              child: TextButton(
                                onPressed: _openReplyEditor,
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.secondary,
                                ),
                                child: const Text(
                                  'Open Editor & Preview',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                        ),
                        AppTextField(
                          controller: _replyController,
                          hintText: 'Enter automated WhatsApp reply...',
                          maxLines: 4,
                          validator: (v) => FormValidators.validateRequired(
                            v,
                            fieldName: 'Reply message',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppPrimaryButton(
                    label: _isEditing ? 'Save Changes' : 'Save Automation',
                    icon: Icons.check_rounded,
                    onPressed: _save,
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

import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/utils/form_validators.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../domain/sms_models.dart';
import 'sms_controller.dart';

/// Create or edit an SMS automation rule (Stitch 3.2_create_sms_automation).
class CreateSmsAutomationScreen extends StatefulWidget {
  const CreateSmsAutomationScreen({
    super.key,
    required this.controller,
    this.existingRule,
  });

  final SmsController controller;
  final SmsAutomationRule? existingRule;

  @override
  State<CreateSmsAutomationScreen> createState() =>
      _CreateSmsAutomationScreenState();
}

class _CreateSmsAutomationScreenState extends State<CreateSmsAutomationScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  late final TextEditingController _keywordController;
  late final TextEditingController _replyController;
  late final TextEditingController _startTimeController;
  late final TextEditingController _endTimeController;

  late SmsTriggerType _triggerType;
  late SmsMatchCondition _matchCondition;
  late bool _caseSensitive;

  bool get _isEditing => widget.existingRule != null;

  @override
  void initState() {
    super.initState();
    final rule = widget.existingRule;
    _nameController = TextEditingController(text: rule?.name ?? '');
    _descController = TextEditingController(text: rule?.description ?? '');
    _keywordController = TextEditingController(text: rule?.keyword ?? '');
    _replyController = TextEditingController(
      text: rule?.replyMessage ??
          'Thanks for messaging us! Our team will reply shortly.',
    );
    _startTimeController =
        TextEditingController(text: rule?.startTime ?? '10:00');
    _endTimeController = TextEditingController(text: rule?.endTime ?? '20:30');
    _triggerType = rule?.triggerType ?? SmsTriggerType.incomingSms;
    _matchCondition = rule?.matchCondition ?? SmsMatchCondition.contains;
    _caseSensitive = rule?.caseSensitive ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _keywordController.dispose();
    _replyController.dispose();
    _startTimeController.dispose();
    _endTimeController.dispose();
    super.dispose();
  }

  Future<void> _openReplyEditor() async {
    final result = await Navigator.of(context).pushNamed(
      AppRoutes.smsReplyEditor,
      arguments: _replyController.text,
    );
    if (result is String && mounted) {
      setState(() => _replyController.text = result);
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final existing = widget.existingRule;
    final rule = SmsAutomationRule(
      id: existing?.id ?? 'sms-${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      description: _descController.text.trim(),
      triggerType: _triggerType,
      replyMessage: _replyController.text.trim(),
      isActive: existing?.isActive ?? true,
      repliesCount: existing?.repliesCount ?? 0,
      keyword: _keywordController.text.trim(),
      matchCondition: _matchCondition,
      caseSensitive: _caseSensitive,
      startTime: _startTimeController.text.trim(),
      endTime: _endTimeController.text.trim(),
    );

    widget.controller.saveRule(rule);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final len = _replyController.text.length;
    final segments = (len / 160).ceil().clamp(1, 10);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit SMS Automation' : 'Create SMS Automation'),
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
                          hintText: 'e.g., Customer Welcome',
                          textInputAction: TextInputAction.next,
                          validator: (v) => FormValidators.validateRequired(
                            v,
                            fieldName: 'Automation name',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        AppTextField(
                          controller: _descController,
                          label: 'Description',
                          hintText: 'Short description of this rule',
                          textInputAction: TextInputAction.next,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const SectionHeading(
                    title: 'Trigger Type',
                    subtitle: 'Select when this SMS automation should run',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _TriggerOptionCard(
                    title: 'Any Incoming SMS',
                    subtitle: 'Respond to every incoming customer SMS',
                    selected: _triggerType == SmsTriggerType.incomingSms,
                    onTap: () => setState(
                      () => _triggerType = SmsTriggerType.incomingSms,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm + 2),
                  _TriggerOptionCard(
                    title: 'Keyword Match',
                    subtitle: 'Trigger when message matches specific keywords',
                    selected: _triggerType == SmsTriggerType.keywordMatch,
                    onTap: () => setState(
                      () => _triggerType = SmsTriggerType.keywordMatch,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm + 2),
                  _TriggerOptionCard(
                    title: 'Business Hours Condition',
                    subtitle: 'Send replies based on store schedule',
                    selected: _triggerType == SmsTriggerType.businessHours,
                    onTap: () => setState(
                      () => _triggerType = SmsTriggerType.businessHours,
                    ),
                  ),
                  if (_triggerType == SmsTriggerType.keywordMatch) ...[
                    const SizedBox(height: AppSpacing.lg),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AppTextField(
                            controller: _keywordController,
                            label: 'Keyword',
                            hintText: 'e.g., PRICE, MENU',
                            validator: (v) => FormValidators.validateRequired(
                              v,
                              fieldName: 'Keyword',
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Wrap(
                            spacing: AppSpacing.sm,
                            children: [
                              ChoiceChip(
                                label: const Text('Contains'),
                                selected: _matchCondition ==
                                    SmsMatchCondition.contains,
                                onSelected: (_) => setState(
                                  () => _matchCondition =
                                      SmsMatchCondition.contains,
                                ),
                              ),
                              ChoiceChip(
                                label: const Text('Exact Match'),
                                selected: _matchCondition ==
                                    SmsMatchCondition.exactMatch,
                                onSelected: (_) => setState(
                                  () => _matchCondition =
                                      SmsMatchCondition.exactMatch,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text('Case-sensitive'),
                            value: _caseSensitive,
                            onChanged: (v) =>
                                setState(() => _caseSensitive = v),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (_triggerType == SmsTriggerType.businessHours) ...[
                    const SizedBox(height: AppSpacing.lg),
                    AppCard(
                      child: Row(
                        children: [
                          Expanded(
                            child: AppTextField(
                              controller: _startTimeController,
                              label: 'Start Time',
                              hintText: '10:00',
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: AppTextField(
                              controller: _endTimeController,
                              label: 'End Time',
                              hintText: '20:30',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Reply Message',
                                style: textTheme.labelLarge,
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
                          hintText: 'Enter your automated SMS reply...',
                          maxLines: 4,
                          onChanged: (_) => setState(() {}),
                          validator: (v) => FormValidators.validateRequired(
                            v,
                            fieldName: 'Reply message',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: [
                            for (final preset in const [
                              'Business is currently closed.',
                              'We received your message.',
                              'We will contact you shortly.',
                            ])
                              ActionChip(
                                label: Text(preset),
                                onPressed: () => setState(() {
                                  _replyController.text = preset;
                                }),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          '$len / ${segments * 160} · $segments SMS',
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.secondary,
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

class _TriggerOptionCard extends StatelessWidget {
  const _TriggerOptionCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      borderColor: selected ? AppColors.primary : AppColors.borderSubtle,
      backgroundColor: selected ? AppColors.surfaceElevated : AppColors.surface,
      child: Row(
        children: [
          Icon(
            selected
                ? Icons.radio_button_checked_rounded
                : Icons.radio_button_off_rounded,
            color: selected ? AppColors.primary : AppColors.textSecondary,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

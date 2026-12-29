import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../domain/automation_rule_models.dart';
import '../domain/unified_automation_models.dart';
import 'unified_automations_controller.dart';

/// Reusable Rule Builder screen for creating and editing SMS, WhatsApp, and
/// Call automations using structured JSONB conditions.
class AutomationRuleBuilderScreen extends StatefulWidget {
  const AutomationRuleBuilderScreen({
    super.key,
    required this.controller,
    this.existingRule,
    this.initialChannel,
  });

  final UnifiedAutomationsController controller;
  final UnifiedAutomationRule? existingRule;
  final AutomationChannel? initialChannel;

  @override
  State<AutomationRuleBuilderScreen> createState() =>
      _AutomationRuleBuilderScreenState();
}

class _AutomationRuleBuilderScreenState
    extends State<AutomationRuleBuilderScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _keywordsController;
  late final TextEditingController _responseController;
  late final TextEditingController _cooldownController;

  late AutomationChannel _channel;
  late AutomationTriggerType _triggerType;
  late AutomationResponseType _responseType;
  String _matchMode = 'any';
  bool _workingHoursOnly = false;
  bool _isEnabled = true;

  bool get _isEditing => widget.existingRule != null;

  @override
  void initState() {
    super.initState();
    widget.controller.clearError();

    final existing = widget.existingRule;
    final record =
        existing != null ? widget.controller.findRecordById(existing.id) : null;
    final firstRule =
        record != null && record.rules.isNotEmpty ? record.rules.first : null;

    _channel = record?.automationType ??
        (existing != null
            ? switch (existing.channel) {
                UnifiedChannel.sms => AutomationChannel.sms,
                UnifiedChannel.whatsapp => AutomationChannel.whatsapp,
                UnifiedChannel.call => AutomationChannel.call,
              }
            : (widget.initialChannel ?? AutomationChannel.sms));

    final validTriggers = AutomationTriggerType.forChannel(_channel);
    _triggerType = firstRule != null && validTriggers.contains(firstRule.triggerType)
        ? firstRule.triggerType
        : validTriggers.first;

    _responseType = firstRule?.responseType ??
        switch (_channel) {
          AutomationChannel.sms => AutomationResponseType.smsAutoReply,
          AutomationChannel.whatsapp => AutomationResponseType.textReply,
          AutomationChannel.call => AutomationResponseType.smsAutoReply,
        };

    _nameController = TextEditingController(
      text: record?.automationName ?? existing?.name ?? '',
    );
    _descriptionController = TextEditingController(
      text: record?.description ?? '',
    );
    _responseController = TextEditingController(
      text: firstRule?.responseContent ?? existing?.configuredResponse ?? '',
    );

    final cond = firstRule?.conditions ?? const <String, dynamic>{};
    _matchMode = (cond['match_mode'] as String?) ?? 'any';
    final keywordsList = (cond['keywords'] as List?)?.cast<String>() ?? const [];
    _keywordsController = TextEditingController(text: keywordsList.join(', '));
    _cooldownController = TextEditingController(
      text: '${cond['cooldown_minutes'] ?? 30}',
    );
    _workingHoursOnly =
        (firstRule?.scheduleSettings?['working_hours_only'] as bool?) ?? false;
    _isEnabled = record?.isEnabled ??
        (existing == null ? true : existing.status == UnifiedRuleStatus.active);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _keywordsController.dispose();
    _responseController.dispose();
    _cooldownController.dispose();
    super.dispose();
  }

  void _onChannelChanged(AutomationChannel next) {
    setState(() {
      _channel = next;
      _triggerType = AutomationTriggerType.forChannel(next).first;
      _responseType = switch (next) {
        AutomationChannel.sms => AutomationResponseType.smsAutoReply,
        AutomationChannel.whatsapp => AutomationResponseType.textReply,
        AutomationChannel.call => AutomationResponseType.smsAutoReply,
      };
      if (next == AutomationChannel.call && _matchMode == 'keyword') {
        _matchMode = 'any';
      }
    });
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final keywords = _keywordsController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final cooldown = int.tryParse(_cooldownController.text.trim()) ?? 30;
    final conditions = <String, dynamic>{
      'match_mode': _matchMode,
      if (_matchMode == 'keyword') 'keywords': keywords,
      'cooldown_minutes': cooldown < 0 ? 0 : cooldown,
    };
    final scheduleSettings = <String, dynamic>{
      'working_hours_only': _workingHoursOnly,
    };

    final ok = await widget.controller.saveAutomation(
      existingId: widget.existingRule?.id,
      automationName: _nameController.text,
      channel: _channel,
      description: _descriptionController.text,
      isEnabled: _isEnabled,
      triggerType: _triggerType,
      conditions: conditions,
      responseType: _responseType,
      responseContent: _responseController.text,
      scheduleSettings: scheduleSettings,
    );

    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Automation updated successfully.'
                : 'Automation saved to rules engine.',
          ),
        ),
      );
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final triggers = AutomationTriggerType.forChannel(_channel);

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final isSaving = widget.controller.isSaving;
        final error = widget.controller.errorMessage;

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
                      if (error != null) ...[
                        AppCard(
                          backgroundColor: AppColors.errorContainer,
                          borderColor: AppColors.error.withValues(alpha: 0.4),
                          child: Text(
                            error,
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.onErrorContainer,
                            ),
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
                              label: 'Automation Name',
                              hintText: 'e.g., Missed Call Auto-Reply',
                              enabled: !isSaving,
                              validator: (v) => (v == null || v.trim().length < 2)
                                  ? 'Automation name is required.'
                                  : null,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            AppTextField(
                              controller: _descriptionController,
                              label: 'Description (Optional)',
                              hintText: 'Short note about this rule',
                              enabled: !isSaving,
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Text(
                              'Automation Channel',
                              style: textTheme.labelLarge,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.sm,
                              children: AutomationChannel.values.map((ch) {
                                return ChoiceChip(
                                  label: Text(ch.dbValue),
                                  selected: _channel == ch,
                                  onSelected: isSaving
                                      ? null
                                      : (_) => _onChannelChanged(ch),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Trigger Event', style: textTheme.labelLarge),
                            const SizedBox(height: AppSpacing.sm),
                            DropdownButtonFormField<AutomationTriggerType>(
                              initialValue: _triggerType,
                              isExpanded: true,
                              dropdownColor: AppColors.surfaceElevated,
                              items: triggers
                                  .map(
                                    (t) => DropdownMenuItem(
                                      value: t,
                                      child: Text(
                                        t.label,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: isSaving
                                  ? null
                                  : (v) {
                                      if (v != null) {
                                        setState(() => _triggerType = v);
                                      }
                                    },
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              _triggerType.platformNotice,
                              style: textTheme.bodySmall,
                            ),
                            if (_channel != AutomationChannel.call) ...[
                              const SizedBox(height: AppSpacing.lg),
                              Text('Conditions', style: textTheme.labelLarge),
                              const SizedBox(height: AppSpacing.sm),
                              Wrap(
                                spacing: AppSpacing.sm,
                                children: [
                                  ChoiceChip(
                                    label: const Text('Any Event'),
                                    selected: _matchMode == 'any',
                                    onSelected: isSaving
                                        ? null
                                        : (_) => setState(() => _matchMode = 'any'),
                                  ),
                                  ChoiceChip(
                                    label: const Text('Keyword Match'),
                                    selected: _matchMode == 'keyword',
                                    onSelected: isSaving
                                        ? null
                                        : (_) =>
                                            setState(() => _matchMode = 'keyword'),
                                  ),
                                ],
                              ),
                              if (_matchMode == 'keyword') ...[
                                const SizedBox(height: AppSpacing.md),
                                AppTextField(
                                  controller: _keywordsController,
                                  label: 'Trigger Keywords (comma-separated)',
                                  hintText: 'PRICE, ORDER, TIMING',
                                  enabled: !isSaving,
                                  validator: (v) {
                                    if (_matchMode != 'keyword') return null;
                                    final hasKw = (v ?? '')
                                        .split(',')
                                        .any((s) => s.trim().isNotEmpty);
                                    return hasKw
                                        ? null
                                        : 'Enter at least one keyword.';
                                  },
                                ),
                              ],
                            ],
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(
                              controller: _cooldownController,
                              label: 'Cooldown Minutes (Per Customer)',
                              keyboardType: TextInputType.number,
                              enabled: !isSaving,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                'Run During Business Hours Only',
                                style: textTheme.bodyMedium,
                              ),
                              value: _workingHoursOnly,
                              onChanged: isSaving
                                  ? null
                                  : (v) =>
                                      setState(() => _workingHoursOnly = v),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Response Configuration',
                              style: textTheme.labelLarge,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            DropdownButtonFormField<AutomationResponseType>(
                              initialValue: _responseType,
                              isExpanded: true,
                              dropdownColor: AppColors.surfaceElevated,
                              items: AutomationResponseType.values
                                  .map(
                                    (r) => DropdownMenuItem(
                                      value: r,
                                      child: Text(
                                        r.label,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: isSaving
                                  ? null
                                  : (v) {
                                      if (v != null) {
                                        setState(() => _responseType = v);
                                      }
                                    },
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(
                              controller: _responseController,
                              label: 'Response Content',
                              hintText: 'Enter automated reply message...',
                              maxLines: 4,
                              enabled: !isSaving,
                              validator: (v) => (v == null || v.trim().isEmpty)
                                  ? 'Response content is required.'
                                  : null,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                'Automation Enabled',
                                style: textTheme.bodyMedium,
                              ),
                              subtitle: Text(
                                'Disabled automations will not execute.',
                                style: textTheme.bodySmall,
                              ),
                              value: _isEnabled,
                              onChanged: isSaving
                                  ? null
                                  : (v) => setState(() => _isEnabled = v),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      AppPrimaryButton(
                        label: _isEditing ? 'Save Changes' : 'Save Automation',
                        icon: Icons.check_rounded,
                        isLoading: isSaving,
                        onPressed: _save,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppSecondaryButton(
                        label: 'Cancel',
                        onPressed: isSaving
                            ? null
                            : () => Navigator.of(context).pop(),
                      ),
                    ],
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

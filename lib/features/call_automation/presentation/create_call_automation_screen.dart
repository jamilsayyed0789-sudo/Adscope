import 'package:flutter/material.dart';

import '../../../core/utils/form_validators.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../domain/call_models.dart';
import 'call_controller.dart';

/// Create or edit a Call Automation rule (Stitch 5.2_create_call_automation).
class CreateCallAutomationScreen extends StatefulWidget {
  const CreateCallAutomationScreen({
    super.key,
    required this.controller,
    this.initialEventType,
    this.existingRule,
  });

  final CallController controller;
  final CallEventType? initialEventType;
  final CallAutomationRule? existingRule;

  @override
  State<CreateCallAutomationScreen> createState() =>
      _CreateCallAutomationScreenState();
}

class _CreateCallAutomationScreenState
    extends State<CreateCallAutomationScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _messageController;
  late CallEventType _eventType;
  late CallResponseChannel _channel;
  late bool _onlyUnknown;
  late bool _businessHoursOnly;

  bool get _isEditing => widget.existingRule != null;

  @override
  void initState() {
    super.initState();
    final rule = widget.existingRule;
    _eventType =
        rule?.eventType ?? widget.initialEventType ?? CallEventType.missedCall;
    _channel = rule?.responseChannel ?? CallResponseChannel.smsReply;
    _onlyUnknown = rule?.onlyUnknownNumbers ?? false;
    _businessHoursOnly = rule?.businessHoursOnly ?? false;
    _nameController = TextEditingController(
      text: rule?.name ?? _defaultName(_eventType),
    );
    _messageController = TextEditingController(
      text: rule?.responseMessage ??
          'Sorry we missed your call at Sharma Electronics! We will get back to you shortly.',
    );
  }

  String _defaultName(CallEventType type) {
    return switch (type) {
      CallEventType.incomingCall => 'Incoming Call Greeting',
      CallEventType.missedCall => 'Missed Call Follow-up',
      CallEventType.rejectedCall => 'Rejected Call Reply',
      CallEventType.outgoingCall => 'Outgoing Call Follow-up',
      CallEventType.unansweredCall => 'Unanswered Call Reply',
    };
  }

  @override
  void dispose() {
    _nameController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final existing = widget.existingRule;
    final rule = CallAutomationRule(
      id: existing?.id ?? 'call-${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      eventType: _eventType,
      responseChannel: _channel,
      responseMessage: _messageController.text.trim(),
      isActive: existing?.isActive ?? true,
      onlyUnknownNumbers: _onlyUnknown,
      businessHoursOnly: _businessHoursOnly,
      triggersCount: existing?.triggersCount ?? 0,
    );
    widget.controller.saveRule(rule);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Edit Call Automation' : 'Create Call Automation',
        ),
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
                          label: 'Rule Name',
                          hintText: 'e.g., Missed Customer Call',
                          validator: (v) => FormValidators.validateRequired(
                            v,
                            fieldName: 'Rule name',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text('Call Event Type', style: textTheme.labelLarge),
                        const SizedBox(height: AppSpacing.sm),
                        DropdownButtonFormField<CallEventType>(
                          initialValue: _eventType,
                          dropdownColor: AppColors.surfaceElevated,
                          items: const [
                            DropdownMenuItem(
                              value: CallEventType.incomingCall,
                              child: Text('Incoming Call'),
                            ),
                            DropdownMenuItem(
                              value: CallEventType.missedCall,
                              child: Text('Missed Call'),
                            ),
                            DropdownMenuItem(
                              value: CallEventType.rejectedCall,
                              child: Text('Rejected Call'),
                            ),
                            DropdownMenuItem(
                              value: CallEventType.outgoingCall,
                              child: Text('Outgoing Call'),
                            ),
                            DropdownMenuItem(
                              value: CallEventType.unansweredCall,
                              child: Text('Unanswered Call'),
                            ),
                          ],
                          onChanged: (v) {
                            if (v != null) setState(() => _eventType = v);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Conditions', style: textTheme.titleMedium),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Only unknown numbers'),
                          value: _onlyUnknown,
                          onChanged: (v) => setState(() => _onlyUnknown = v),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Business hours only'),
                          value: _businessHoursOnly,
                          onChanged: (v) =>
                              setState(() => _businessHoursOnly = v),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Response Action', style: textTheme.titleMedium),
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.sm,
                          children: [
                            ChoiceChip(
                              label: const Text('SMS Auto-Reply'),
                              selected:
                                  _channel == CallResponseChannel.smsReply,
                              onSelected: (_) => setState(
                                () => _channel = CallResponseChannel.smsReply,
                              ),
                            ),
                            ChoiceChip(
                              label: const Text('WhatsApp (Where Permitted)'),
                              selected: _channel ==
                                  CallResponseChannel.whatsappTemplate,
                              onSelected: (_) => setState(
                                () => _channel =
                                    CallResponseChannel.whatsappTemplate,
                              ),
                            ),
                          ],
                        ),
                        if (_channel ==
                            CallResponseChannel.whatsappTemplate) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'Meta policy: WhatsApp responses require official WABA connection, customer opt-in, and an approved template.',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.warning,
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.lg),
                        AppTextField(
                          controller: _messageController,
                          label: 'Response Message',
                          hintText: 'Enter automated follow-up message...',
                          maxLines: 4,
                          onChanged: (_) => setState(() {}),
                          validator: (v) => FormValidators.validateRequired(
                            v,
                            fieldName: 'Response message',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  AppCard(
                    backgroundColor: AppColors.surfaceSubtle,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Rule Preview', style: textTheme.labelLarge),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'When ${_defaultName(_eventType)} occurs → ${_channel == CallResponseChannel.smsReply ? "Send SMS" : "Send WhatsApp Template"}: "${_messageController.text}"',
                          style: textTheme.bodySmall,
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

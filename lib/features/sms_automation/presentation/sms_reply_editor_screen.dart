import 'package:flutter/material.dart';

import '../../../core/utils/form_validators.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';

/// Auto-reply SMS editor with live character counter and preview (Stitch 3.3).
class SmsReplyEditorScreen extends StatefulWidget {
  const SmsReplyEditorScreen({
    super.key,
    required this.initialMessage,
  });

  final String initialMessage;

  @override
  State<SmsReplyEditorScreen> createState() => _SmsReplyEditorScreenState();
}

class _SmsReplyEditorScreenState extends State<SmsReplyEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _messageController;

  @override
  void initState() {
    super.initState();
    _messageController = TextEditingController(text: widget.initialMessage);
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(_messageController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final currentText = _messageController.text;
    final length = currentText.length;
    final segments = (length / 160).ceil().clamp(1, 10);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('SMS Reply Editor')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ResponsiveBody(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Reply message', style: textTheme.labelLarge),
                      Text(
                        '$length / ${segments * 160} · $segments SMS',
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.secondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppTextField(
                    controller: _messageController,
                    hintText: 'Enter automated SMS message...',
                    maxLines: 5,
                    onChanged: (_) => setState(() {}),
                    validator: (v) => FormValidators.validateRequired(
                      v,
                      fieldName: 'Reply message',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Long messages and special characters may use multiple SMS segments.',
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text('Message preview', style: textTheme.labelLarge),
                  const SizedBox(height: AppSpacing.sm),
                  AppCard(
                    borderColor: AppColors.borderSubtle,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.sms_outlined,
                              size: 16,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              'SMS · Business Preview',
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusMd),
                          ),
                          child: Text(
                            currentText.trim().isEmpty
                                ? 'Your reply preview will appear here...'
                                : currentText,
                            style: textTheme.bodyMedium?.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppPrimaryButton(
                    label: 'Save Reply',
                    icon: Icons.check_rounded,
                    onPressed: _save,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppSecondaryButton(
                    label: 'Cancel',
                    onPressed: () => Navigator.of(context).pop(),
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

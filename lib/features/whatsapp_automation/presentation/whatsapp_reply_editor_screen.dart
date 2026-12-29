import 'package:flutter/material.dart';

import '../../../core/utils/form_validators.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';

/// WhatsApp reply message editor with live preview (Stitch 4.4).
class WhatsappReplyEditorScreen extends StatefulWidget {
  const WhatsappReplyEditorScreen({
    super.key,
    required this.initialMessage,
  });

  final String initialMessage;

  @override
  State<WhatsappReplyEditorScreen> createState() =>
      _WhatsappReplyEditorScreenState();
}

class _WhatsappReplyEditorScreenState extends State<WhatsappReplyEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialMessage);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final text = _controller.text;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('WhatsApp Reply Editor')),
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
                        '${text.length} / 1024 chars',
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.secondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  AppTextField(
                    controller: _controller,
                    hintText: 'Enter WhatsApp reply text...',
                    maxLines: 5,
                    onChanged: (_) => setState(() {}),
                    validator: (v) => FormValidators.validateRequired(
                      v,
                      fieldName: 'Reply message',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text('WhatsApp Preview', style: textTheme.labelLarge),
                  const SizedBox(height: AppSpacing.sm),
                  AppCard(
                    borderColor: AppColors.borderSubtle,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.secondaryContainer,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      ),
                      child: Text(
                        text.trim().isEmpty
                            ? 'Your WhatsApp message preview will appear here...'
                            : text,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppPrimaryButton(
                    label: 'Save Reply',
                    icon: Icons.check_rounded,
                    onPressed: () {
                      if (!_formKey.currentState!.validate()) return;
                      Navigator.of(context).pop(_controller.text.trim());
                    },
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

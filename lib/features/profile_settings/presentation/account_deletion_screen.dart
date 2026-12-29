import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import 'profile_controller.dart';

/// Confirmation screen for requesting account deletion via a secure backend workflow.
/// Never deletes an account merely by opening the screen or using client-side admin keys.
class AccountDeletionScreen extends StatefulWidget {
  const AccountDeletionScreen({
    super.key,
    required this.controller,
  });

  final ProfileController controller;

  @override
  State<AccountDeletionScreen> createState() => _AccountDeletionScreenState();
}

class _AccountDeletionScreenState extends State<AccountDeletionScreen> {
  final _reasonController = TextEditingController();
  bool _confirmedImpact = false;
  String? _submissionStatus;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _submitDeletionRequest() async {
    if (!_confirmedImpact) return;
    final confirmed = await showAppConfirmationDialog(
      context,
      title: 'Confirm Deletion Request',
      message:
          'Submit a request to permanently delete your Adsscope account and business automation data?',
      confirmLabel: 'Submit Request',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;

    final result = await widget.controller.submitAccountDeletionRequest(
      reason: _reasonController.text,
    );
    if (!mounted) return;
    setState(() => _submissionStatus = result.statusMessage);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.statusMessage)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Request Account Deletion')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            return SingleChildScrollView(
              child: ResponsiveBody(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppCard(
                      borderColor: AppColors.error.withValues(alpha: 0.4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'What Will Be Deleted',
                            style: textTheme.titleMedium?.copyWith(
                              color: AppColors.error,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            '• User profile and business settings\n'
                            '• SMS, WhatsApp, and Call automation rules\n'
                            '• Activity logs, notifications, and registered FCM device tokens\n'
                            '• Active subscription and authentication account record',
                            style: textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppTextField(
                      controller: _reasonController,
                      label: 'Reason (optional)',
                      hintText: 'Tell us why you are leaving',
                      maxLines: 3,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    CheckboxListTile(
                      value: _confirmedImpact,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(
                        'I understand this request is processed by the backend and cannot be undone once completed.',
                        style: textTheme.bodySmall,
                      ),
                      onChanged: (v) =>
                          setState(() => _confirmedImpact = v ?? false),
                    ),
                    if (_submissionStatus != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      AppCard(
                        borderColor: AppColors.warning.withValues(alpha: 0.5),
                        child: Text(
                          _submissionStatus!,
                          style: textTheme.bodySmall,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    AppSecondaryButton(
                      label: 'Submit Deletion Request',
                      icon: Icons.delete_forever_outlined,
                      isDestructive: true,
                      isLoading: widget.controller.isSaving,
                      onPressed: _confirmedImpact ? _submitDeletionRequest : null,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

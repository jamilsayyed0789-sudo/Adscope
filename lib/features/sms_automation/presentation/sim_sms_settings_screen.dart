import 'package:flutter/material.dart';

import '../../../core/router/app_routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../data/android_sms_service.dart';
import '../domain/sms_models.dart';
import 'sms_controller.dart';

/// SIM-based SMS auto-reply settings, Dual-SIM selection, working hours,
/// and configurable Adsscope daily/monthly limits.
class SimSmsSettingsScreen extends StatefulWidget {
  const SimSmsSettingsScreen({
    super.key,
    required this.controller,
  });

  final SmsController controller;

  @override
  State<SimSmsSettingsScreen> createState() => _SimSmsSettingsScreenState();
}

class _SimSmsSettingsScreenState extends State<SimSmsSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _defaultReplyController;
  late final TextEditingController _dailyLimitController;
  late final TextEditingController _monthlyLimitController;
  late final TextEditingController _startHourController;
  late final TextEditingController _endHourController;
  late final TextEditingController _testPhoneController;
  late final TextEditingController _testMessageController;
  bool _isSendingTest = false;
  String? _testResultMessage;

  @override
  void initState() {
    super.initState();
    final s = widget.controller.settings;
    _defaultReplyController = TextEditingController(text: s.defaultReply);
    _dailyLimitController = TextEditingController(text: '${s.dailyLimit}');
    _monthlyLimitController = TextEditingController(text: '${s.monthlyLimit}');
    _startHourController = TextEditingController(text: s.workingHoursStart);
    _endHourController = TextEditingController(text: s.workingHoursEnd);
    _testPhoneController = TextEditingController();
    _testMessageController = TextEditingController(
      text: 'Test SMS from Adsscope SIM automation.',
    );
  }

  @override
  void dispose() {
    _defaultReplyController.dispose();
    _dailyLimitController.dispose();
    _monthlyLimitController.dispose();
    _startHourController.dispose();
    _endHourController.dispose();
    _testPhoneController.dispose();
    _testMessageController.dispose();
    super.dispose();
  }

  Future<void> _sendTestSms() async {
    final phone = _testPhoneController.text.trim();
    final msg = _testMessageController.text.trim();
    if (phone.isEmpty || msg.isEmpty) {
      setState(() {
        _testResultMessage = 'Enter both a recipient number and test message.';
      });
      return;
    }
    setState(() {
      _isSendingTest = true;
      _testResultMessage = null;
    });
    final res = await widget.controller.sendTestSms(
      recipient: phone,
      message: msg,
    );
    if (!mounted) return;
    setState(() {
      _isSendingTest = false;
      _testResultMessage = res.success
          ? 'SMS submitted to Android SmsManager. Check recipient device.'
          : 'Failed: ${res.errorMessage ?? 'Unknown error'}';
    });
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;
    final current = widget.controller.settings;
    final daily = int.tryParse(_dailyLimitController.text.trim()) ?? 100;
    final monthly = int.tryParse(_monthlyLimitController.text.trim()) ?? 500;

    await widget.controller.updateAutoReplySettings(
      current.copyWith(
        defaultReply: _defaultReplyController.text.trim(),
        dailyLimit: daily,
        monthlyLimit: monthly,
        workingHoursStart: _startHourController.text.trim(),
        workingHoursEnd: _endHourController.text.trim(),
      ),
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('SIM auto-reply settings saved.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('SIM & Auto-Reply Settings'),
        actions: [
          IconButton(
            tooltip: 'Refresh SIMs',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: widget.controller.refreshSims,
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            final s = widget.controller.settings;
            final sims = widget.controller.availableSims;
            final perms = widget.controller.permissions;
            final smsPermsOk =
                perms[SmsPermissionType.sendSms] ==
                    AndroidPermissionState.granted &&
                perms[SmsPermissionType.receiveSms] ==
                    AndroidPermissionState.granted;

            return SingleChildScrollView(
              child: ResponsiveBody(
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!smsPermsOk) ...[
                        AppCard(
                          borderColor: AppColors.warning.withValues(alpha: 0.6),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.warning_amber_rounded,
                                color: AppColors.warning,
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Text(
                                  'SEND_SMS and RECEIVE_SMS permissions are required for SIM-based auto-reply.',
                                  style: textTheme.bodySmall,
                                ),
                              ),
                              TextButton(
                                onPressed: () => Navigator.of(context)
                                    .pushNamed(AppRoutes.smsPermissions),
                                child: const Text('Fix'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      if (widget.controller.isSelectedSimMissing) ...[
                        AppCard(
                          borderColor: AppColors.error.withValues(alpha: 0.6),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.sim_card_alert_outlined,
                                color: AppColors.error,
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Text(
                                  'Previously selected SIM is unavailable or removed. Please select an active SIM.',
                                  style: textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      AppCard(
                        padding: EdgeInsets.zero,
                        borderColor: AppColors.borderSubtle,
                        child: SwitchListTile(
                          title: const Text('SMS Auto Reply'),
                          subtitle: const Text(
                            'Automatically reply to incoming SMS using your selected SIM',
                          ),
                          value: s.autoReplyEnabled,
                          onChanged: (enabled) {
                            widget.controller.setSmsAutomationEnabled(enabled);
                            widget.controller.setDeviceSendingAuthorized(enabled);
                            widget.controller.updateAutoReplySettings(
                              s.copyWith(autoReplyEnabled: enabled),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      const SectionHeading(
                        title: 'Dual-SIM Selection',
                        subtitle: 'Choose which SIM sends automatic replies',
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppCard(
                        borderColor: AppColors.borderSubtle,
                        child: sims.isEmpty
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'No active SIM cards detected (or READ_PHONE_STATE not granted).',
                                    style: textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  AppSecondaryButton(
                                    label: 'Grant Phone State & Refresh SIMs',
                                    icon: Icons.sim_card_outlined,
                                    onPressed: () => widget.controller
                                        .requestPermission(
                                      SmsPermissionType.readPhoneState,
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                children: [
                                  for (final sim in sims)
                                    ListTile(
                                      contentPadding: EdgeInsets.zero,
                                      leading: Icon(
                                        s.selectedSimSubscriptionId ==
                                                sim.subscriptionId
                                            ? Icons.radio_button_checked_rounded
                                            : Icons.radio_button_off_rounded,
                                        color: s.selectedSimSubscriptionId ==
                                                sim.subscriptionId
                                            ? AppColors.primary
                                            : AppColors.textSecondary,
                                      ),
                                      title: Text(
                                        'SIM ${sim.slotIndex + 1} · ${sim.carrierName}',
                                      ),
                                      subtitle: Text(
                                        '${sim.displayName} · Sub ID ${sim.subscriptionId}',
                                      ),
                                      onTap: () =>
                                          widget.controller.selectSim(sim),
                                    ),
                                ],
                              ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      const SectionHeading(
                        title: 'Default Auto-Reply & Working Hours',
                        subtitle: 'Used when no keyword rule overrides the reply',
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppCard(
                        borderColor: AppColors.borderSubtle,
                        child: Column(
                          children: [
                            AppTextField(
                              controller: _defaultReplyController,
                              label: 'Default Auto-Reply Message',
                              maxLines: 3,
                              validator: (v) {
                                final text = v?.trim() ?? '';
                                if (text.isEmpty) {
                                  return 'Default reply message is required';
                                }
                                if (text.length > 480) {
                                  return 'Keep auto-reply under 480 characters';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Row(
                              children: [
                                Expanded(
                                  child: AppTextField(
                                    controller: _startHourController,
                                    label: 'Start Time (HH:mm)',
                                    validator: _validateTime,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: AppTextField(
                                    controller: _endHourController,
                                    label: 'End Time (HH:mm)',
                                    validator: _validateTime,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      const SectionHeading(
                        title: 'Adsscope Usage Limits',
                        subtitle: 'Application-level limits (not operator allowances)',
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppCard(
                        borderColor: AppColors.borderSubtle,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Daily: ${widget.controller.dailySentCount} / ${s.dailyLimit} · '
                              'Monthly: ${widget.controller.stats.smsSent} / ${s.monthlyLimit} · '
                              'Failed: ${widget.controller.stats.failedReplies}',
                              style: textTheme.bodySmall,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Row(
                              children: [
                                Expanded(
                                  child: AppTextField(
                                    controller: _dailyLimitController,
                                    label: 'Daily Limit',
                                    keyboardType: TextInputType.number,
                                    validator: _validatePositiveInt,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: AppTextField(
                                    controller: _monthlyLimitController,
                                    label: 'Monthly Limit',
                                    keyboardType: TextInputType.number,
                                    validator: _validatePositiveInt,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              SmsAutoReplySettings.operatorAllowanceDisclaimer,
                              style: textTheme.labelSmall?.copyWith(
                                color: AppColors.warning,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      AppPrimaryButton(
                        label: 'Save SIM & Auto-Reply Settings',
                        icon: Icons.save_outlined,
                        onPressed: _saveSettings,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      const SectionHeading(
                        title: 'Test SIM SMS Sending',
                        subtitle: 'Verify SmsManager directly from your selected SIM',
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppCard(
                        borderColor: AppColors.borderSubtle,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppTextField(
                              controller: _testPhoneController,
                              label: 'Recipient Phone Number',
                              hintText: '+9198XXXXXXXX',
                              keyboardType: TextInputType.phone,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppTextField(
                              controller: _testMessageController,
                              label: 'Test Message',
                              maxLines: 2,
                            ),
                            if (_testResultMessage != null) ...[
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                _testResultMessage!,
                                style: textTheme.bodySmall?.copyWith(
                                  color: _testResultMessage!.startsWith('Failed')
                                      ? AppColors.error
                                      : AppColors.secondary,
                                ),
                              ),
                            ],
                            const SizedBox(height: AppSpacing.md),
                            AppSecondaryButton(
                              label: 'Send Test SMS',
                              icon: Icons.send_rounded,
                              isLoading: _isSendingTest,
                              onPressed: _sendTestSms,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  String? _validateTime(String? value) {
    final text = value?.trim() ?? '';
    if (!RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(text)) {
      return 'Use HH:mm';
    }
    return null;
  }

  String? _validatePositiveInt(String? value) {
    final n = int.tryParse(value?.trim() ?? '');
    if (n == null || n <= 0) return 'Enter > 0';
    return null;
  }
}

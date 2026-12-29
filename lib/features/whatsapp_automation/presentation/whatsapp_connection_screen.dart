import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../domain/whatsapp_models.dart';
import 'whatsapp_controller.dart';

/// Official Meta WhatsApp Business Platform connection flow (Stitch 4.2).
class WhatsappConnectionScreen extends StatefulWidget {
  const WhatsappConnectionScreen({
    super.key,
    required this.controller,
  });

  final WhatsappController controller;

  @override
  State<WhatsappConnectionScreen> createState() =>
      _WhatsappConnectionScreenState();
}

class _WhatsappConnectionScreenState extends State<WhatsappConnectionScreen> {
  String? _feedback;

  Future<void> _connect() async {
    await widget.controller.connectDemo();
    if (!mounted) return;
    setState(() {
      _feedback =
          'Demo connection preview enabled. Real Meta Embedded Signup requires backend OAuth.';
    });
  }

  Future<void> _disconnect() async {
    final confirmed = await showAppConfirmationDialog(
      context,
      title: 'Disconnect WhatsApp Business',
      message:
          'Disconnecting pauses all WhatsApp Business Platform automations until reconnected.',
      confirmLabel: 'Disconnect',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;
    await widget.controller.disconnect();
    if (!mounted) return;
    setState(() {
      _feedback = 'WhatsApp Business account disconnected.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('WhatsApp Connection')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            final account = widget.controller.account;
            final isConnected =
                account.status == WhatsappConnectionStatus.connectedDemo;
            final isBusy = widget.controller.isBusy;

            return SingleChildScrollView(
              child: ResponsiveBody(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppCard(
                      borderColor: AppColors.borderSubtle,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: AppColors.secondaryContainer,
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusMd,
                                  ),
                                ),
                                child: const Icon(
                                  Icons.verified_outlined,
                                  color: AppColors.onSecondaryContainer,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'WHATSAPP BUSINESS PLATFORM',
                                      style: textTheme.labelSmall?.copyWith(
                                        color: AppColors.secondary,
                                      ),
                                    ),
                                    Text(
                                      account.businessName,
                                      style: textTheme.titleMedium,
                                    ),
                                  ],
                                ),
                              ),
                              StatusBadge(
                                label: isConnected
                                    ? 'Connected (Demo)'
                                    : 'Not Connected',
                                variant: isConnected
                                    ? StatusBadgeVariant.success
                                    : StatusBadgeVariant.warning,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          const Divider(),
                          const SizedBox(height: AppSpacing.md),
                          _InfoRow(
                            label: 'Business Phone Number',
                            value: account.maskedPhoneNumber,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _InfoRow(
                            label: 'Phone Number ID',
                            value: account.phoneNumberId,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _InfoRow(
                            label: 'WhatsApp Business Account ID',
                            value: account.wabaId,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppCard(
                      borderColor: AppColors.borderSubtle,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.shield_outlined,
                                color: AppColors.secondary,
                                size: 20,
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Text(
                                  'Connect your business WhatsApp account securely through the official Meta Cloud API integration.',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.md),
                          const Divider(),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'Platform Rules & Access',
                            style: textTheme.titleSmall,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          const _PolicyBullet(
                            text:
                                'Uses official Meta Embedded Signup / OAuth (no QR-code or WhatsApp Web automation).',
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          const _PolicyBullet(
                            text:
                                'Requires customer opt-in consent and approved templates outside the 24-hour service window.',
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          const _PolicyBullet(
                            text:
                                'Messages are billed per Meta conversation/template category.',
                          ),
                        ],
                      ),
                    ),
                    if (_feedback != null) ...[
                      const SizedBox(height: AppSpacing.lg),
                      AppCard(
                        backgroundColor: AppColors.secondaryContainer,
                        borderColor: AppColors.secondary.withValues(alpha: 0.4),
                        child: Text(
                          _feedback!,
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    AppPrimaryButton(
                      label: 'Connect WhatsApp Business',
                      isLoading: isBusy,
                      onPressed: _connect,
                    ),
                    if (isConnected) ...[
                      const SizedBox(height: AppSpacing.md),
                      AppSecondaryButton(
                        label: 'Disconnect',
                        isLoading: isBusy,
                        onPressed: _disconnect,
                      ),
                    ],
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

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: Theme.of(context).textTheme.labelMedium,
          ),
        ),
      ],
    );
  }
}

class _PolicyBullet extends StatelessWidget {
  const _PolicyBullet({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.check_circle_outline_rounded,
          color: AppColors.success,
          size: 16,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodySmall),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';

import '../../../core/utils/form_validators.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../domain/whatsapp_models.dart';
import 'whatsapp_controller.dart';

/// Meta WhatsApp Business template management screen (Stitch 4.6).
class WhatsappTemplatesScreen extends StatefulWidget {
  const WhatsappTemplatesScreen({
    super.key,
    required this.controller,
  });

  final WhatsappController controller;

  @override
  State<WhatsappTemplatesScreen> createState() =>
      _WhatsappTemplatesScreenState();
}

class _WhatsappTemplatesScreenState extends State<WhatsappTemplatesScreen> {
  String? _syncNote;

  Future<void> _refresh() async {
    await widget.controller.refreshTemplates();
    if (!mounted) return;
    setState(() {
      _syncNote =
          'Template statuses checked in demo mode (Meta approval requires backend sync).';
    });
  }

  Future<void> _openCreateTemplateDialog() async {
    final nameController = TextEditingController();
    final bodyController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    var category = WhatsappTemplateCategory.utility;

    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                'Submit Template Draft',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppTextField(
                        controller: nameController,
                        label: 'Template Name',
                        hintText: 'e.g., order_update_v1',
                        validator: (v) => FormValidators.validateRequired(
                          v,
                          fieldName: 'Template name',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Category',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      DropdownButtonFormField<WhatsappTemplateCategory>(
                        initialValue: category,
                        dropdownColor: AppColors.surfaceElevated,
                        items: const [
                          DropdownMenuItem(
                            value: WhatsappTemplateCategory.utility,
                            child: Text('Utility'),
                          ),
                          DropdownMenuItem(
                            value: WhatsappTemplateCategory.marketing,
                            child: Text('Marketing'),
                          ),
                          DropdownMenuItem(
                            value: WhatsappTemplateCategory.authentication,
                            child: Text('Authentication'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) setDialogState(() => category = v);
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        controller: bodyController,
                        label: 'Template Body',
                        hintText: 'Hi {{1}}, your order is confirmed.',
                        maxLines: 3,
                        validator: (v) => FormValidators.validateRequired(
                          v,
                          fieldName: 'Template body',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () {
                    if (!formKey.currentState!.validate()) return;
                    Navigator.of(dialogContext).pop(true);
                  },
                  child: const Text('Submit Draft'),
                ),
              ],
            );
          },
        );
      },
    );

    if (created == true && mounted) {
      widget.controller.submitTemplateDraft(
        name: nameController.text,
        category: category,
        body: bodyController.text,
      );
      setState(() {
        _syncNote =
            'Template saved as Pending. Approval can only be granted by Meta.';
      });
    }
    nameController.dispose();
    bodyController.dispose();
  }

  void _showPreview(WhatsappTemplate template) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(template.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${template.categoryLabel} · ${template.language}',
              style: Theme.of(dialogContext).textTheme.bodySmall,
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.secondaryContainer,
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Text(
                template.body,
                style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(
                      color: AppColors.onSecondaryContainer,
                    ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('WhatsApp Templates'),
        actions: [
          IconButton(
            onPressed: _refresh,
            tooltip: 'Refresh Status',
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            final templates = widget.controller.templates;

            return ListView(
              padding: EdgeInsets.zero,
              children: [
                ResponsiveBody(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: AppPrimaryButton(
                              label: 'Create Template',
                              icon: Icons.add_rounded,
                              onPressed: _openCreateTemplateDialog,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm + 2),
                          Expanded(
                            child: AppSecondaryButton(
                              label: 'Refresh Status',
                              icon: Icons.sync_rounded,
                              isLoading: widget.controller.isBusy,
                              onPressed: _refresh,
                            ),
                          ),
                        ],
                      ),
                      if (_syncNote != null) ...[
                        const SizedBox(height: AppSpacing.md),
                        AppCard(
                          backgroundColor: AppColors.secondaryContainer,
                          borderColor:
                              AppColors.secondary.withValues(alpha: 0.4),
                          child: Text(
                            _syncNote!,
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.onSecondaryContainer,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.lg),
                      for (final template in templates) ...[
                        AppCard(
                          borderColor:
                              template.status == WhatsappTemplateStatus.rejected
                                  ? AppColors.error.withValues(alpha: 0.45)
                                  : AppColors.borderSubtle,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          template.name,
                                          style: textTheme.titleMedium,
                                        ),
                                        Text(
                                          '${template.categoryLabel} · ${template.language}',
                                          style: textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  StatusBadge(
                                    label: switch (template.status) {
                                      WhatsappTemplateStatus.approved =>
                                        'Approved',
                                      WhatsappTemplateStatus.pending =>
                                        'Pending',
                                      WhatsappTemplateStatus.rejected =>
                                        'Rejected',
                                    },
                                    variant: switch (template.status) {
                                      WhatsappTemplateStatus.approved =>
                                        StatusBadgeVariant.success,
                                      WhatsappTemplateStatus.pending =>
                                        StatusBadgeVariant.warning,
                                      WhatsappTemplateStatus.rejected =>
                                        StatusBadgeVariant.error,
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(AppSpacing.md),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceSubtle,
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusMd,
                                  ),
                                  border: Border.all(
                                    color: AppColors.borderSubtle,
                                  ),
                                ),
                                child: Text(
                                  template.body,
                                  style: textTheme.bodySmall,
                                ),
                              ),
                              if (template.rejectionReason != null) ...[
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  'Reason: ${template.rejectionReason}',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: AppColors.error,
                                  ),
                                ),
                              ],
                              const SizedBox(height: AppSpacing.md),
                              Align(
                                alignment: Alignment.centerRight,
                                child: AppSecondaryButton(
                                  label: 'View Template',
                                  isFullWidth: false,
                                  onPressed: () => _showPreview(template),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

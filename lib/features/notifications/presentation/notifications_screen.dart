import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_spacing.dart';
import '../../../widgets/widgets.dart';
import '../domain/notification_models.dart';
import 'notifications_controller.dart';

/// In-app Notification Center screen following the Adsscope dark UI design.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    required this.controller,
  });

  final NotificationsController controller;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    widget.controller.load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          ListenableBuilder(
            listenable: widget.controller,
            builder: (context, _) {
              if (widget.controller.unreadCount == 0) {
                return const SizedBox.shrink();
              }
              return TextButton(
                onPressed: widget.controller.markAllAsRead,
                child: const Text('Mark All as Read'),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.controller,
          builder: (context, _) {
            if (widget.controller.isLoading &&
                widget.controller.notifications.isEmpty) {
              return const AppListSkeleton();
            }

            if (widget.controller.errorMessage != null &&
                widget.controller.notifications.isEmpty) {
              return AppErrorState(
                description: widget.controller.errorMessage!,
                onRetry: widget.controller.load,
              );
            }

            final filtered = widget.controller.filteredNotifications;

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    AppSpacing.sm,
                  ),
                  child: _FilterChipsRow(
                    selected: widget.controller.filter,
                    unreadCount: widget.controller.unreadCount,
                    onSelected: widget.controller.setFilter,
                  ),
                ),
                Expanded(
                  child: filtered.isEmpty
                      ? ResponsiveBody(
                          child: AppEmptyState(
                            icon: Icons.notifications_none_rounded,
                            title: _emptyTitle(widget.controller.filter),
                            description: _emptyDescription(
                              widget.controller.filter,
                            ),
                            actionLabel: 'Refresh',
                            onAction: widget.controller.load,
                          ),
                        )
                      : RefreshIndicator(
                          color: AppColors.primary,
                          backgroundColor: AppColors.surface,
                          onRefresh: widget.controller.load,
                          child: ListView.separated(
                            padding: const EdgeInsets.all(AppSpacing.lg),
                            itemCount: filtered.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: AppSpacing.md),
                            itemBuilder: (context, index) {
                              final item = filtered[index];
                              return _NotificationCard(
                                notification: item,
                                onTap: () async {
                                  await widget.controller.markAsRead(item.id);
                                  if (!context.mounted) return;
                                  Navigator.of(context)
                                      .pushNamed(item.targetRoute);
                                },
                                onDelete: () => widget.controller
                                    .deleteNotification(item.id),
                              );
                            },
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  String _emptyTitle(NotificationFilter filter) {
    switch (filter) {
      case NotificationFilter.all:
        return 'No Notifications Yet';
      case NotificationFilter.unread:
        return 'No Unread Notifications';
      case NotificationFilter.read:
        return 'No Read Notifications';
    }
  }

  String _emptyDescription(NotificationFilter filter) {
    switch (filter) {
      case NotificationFilter.all:
        return 'Automation alerts, quota warnings, subscription updates, and security alerts will appear here.';
      case NotificationFilter.unread:
        return 'You are all caught up.';
      case NotificationFilter.read:
        return 'Read notifications will appear here.';
    }
  }
}

class _FilterChipsRow extends StatelessWidget {
  const _FilterChipsRow({
    required this.selected,
    required this.unreadCount,
    required this.onSelected,
  });

  final NotificationFilter selected;
  final int unreadCount;
  final ValueChanged<NotificationFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildChip('All', NotificationFilter.all),
        const SizedBox(width: AppSpacing.sm),
        _buildChip(
          unreadCount > 0 ? 'Unread ($unreadCount)' : 'Unread',
          NotificationFilter.unread,
        ),
        const SizedBox(width: AppSpacing.sm),
        _buildChip('Read', NotificationFilter.read),
      ],
    );
  }

  Widget _buildChip(String label, NotificationFilter value) {
    final isSelected = selected == value;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: AppColors.primary.withValues(alpha: 0.22),
      backgroundColor: AppColors.surface,
      side: BorderSide(
        color: isSelected ? AppColors.primary : AppColors.borderSubtle,
      ),
      labelStyle: TextStyle(
        color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
      ),
      onSelected: (_) => onSelected(value),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.notification,
    required this.onTap,
    required this.onDelete,
  });

  final AppNotification notification;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final accent = _accentColor(notification.type);

    return AppCard(
      onTap: onTap,
      borderColor: notification.isRead
          ? AppColors.borderSubtle
          : AppColors.primary.withValues(alpha: 0.65),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_iconFor(notification.type), color: accent, size: 20),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        notification.title,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: notification.isRead
                              ? FontWeight.w500
                              : FontWeight.w700,
                        ),
                      ),
                    ),
                    if (!notification.isRead)
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(left: AppSpacing.xs),
                        decoration: const BoxDecoration(
                          color: AppColors.secondary,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  notification.message,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Text(
                      _formatTimestamp(notification.createdAt),
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      tooltip: 'Delete notification',
                      visualDensity: VisualDensity.compact,
                      onPressed: onDelete,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _accentColor(NotificationType type) {
    switch (type) {
      case NotificationType.automationSuccess:
      case NotificationType.subscriptionActivated:
      case NotificationType.paymentSuccess:
        return AppColors.success;
      case NotificationType.smsQuota80:
      case NotificationType.subscriptionExpiring:
      case NotificationType.whatsappAttention:
        return AppColors.warning;
      case NotificationType.automationFailed:
      case NotificationType.smsQuota100:
      case NotificationType.paymentFailed:
      case NotificationType.securityAlert:
        return AppColors.error;
    }
  }

  IconData _iconFor(NotificationType type) {
    switch (type) {
      case NotificationType.automationSuccess:
        return Icons.check_circle_outline_rounded;
      case NotificationType.automationFailed:
        return Icons.error_outline_rounded;
      case NotificationType.smsQuota80:
      case NotificationType.smsQuota100:
        return Icons.sms_failed_outlined;
      case NotificationType.whatsappAttention:
        return Icons.chat_bubble_outline_rounded;
      case NotificationType.subscriptionActivated:
      case NotificationType.subscriptionExpiring:
        return Icons.workspace_premium_outlined;
      case NotificationType.paymentSuccess:
      case NotificationType.paymentFailed:
        return Icons.payments_outlined;
      case NotificationType.securityAlert:
        return Icons.shield_outlined;
    }
  }

  String _formatTimestamp(DateTime dt) {
    final local = dt.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = local.year;
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day/$month/$year · $hour:$minute';
  }
}

import '../../../core/router/app_routes.dart';

/// All supported Adsscope notification event types.
enum NotificationType {
  automationSuccess('automation_success'),
  automationFailed('automation_failed'),
  smsQuota80('sms_quota_80'),
  smsQuota100('sms_quota_100'),
  whatsappAttention('whatsapp_attention'),
  subscriptionActivated('subscription_activated'),
  subscriptionExpiring('subscription_expiring'),
  paymentSuccess('payment_success'),
  paymentFailed('payment_failed'),
  securityAlert('security_alert');

  const NotificationType(this.dbValue);

  final String dbValue;

  static NotificationType fromDb(String? value) {
    for (final type in values) {
      if (type.dbValue == value) return type;
    }
    return NotificationType.securityAlert;
  }
}

/// Filter tabs for the in-app notification center.
enum NotificationFilter { all, unread, read }

/// Represents an in-app notification record.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    required this.isRead,
    required this.createdAt,
    this.relatedRecordId,
    this.metadata = const {},
  });

  final String id;
  final String userId;
  final String title;
  final String message;
  final NotificationType type;
  final bool isRead;
  final DateTime createdAt;
  final String? relatedRecordId;
  final Map<String, dynamic> metadata;

  AppNotification copyWith({
    String? id,
    String? userId,
    String? title,
    String? message,
    NotificationType? type,
    bool? isRead,
    DateTime? createdAt,
    String? relatedRecordId,
    Map<String, dynamic>? metadata,
  }) {
    return AppNotification(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
      relatedRecordId: relatedRecordId ?? this.relatedRecordId,
      metadata: metadata ?? this.metadata,
    );
  }

  /// Resolves the navigation route when a user taps this notification.
  String get targetRoute {
    switch (type) {
      case NotificationType.automationSuccess:
      case NotificationType.automationFailed:
        return AppRoutes.mainShell;
      case NotificationType.smsQuota80:
      case NotificationType.smsQuota100:
        return AppRoutes.smsUsageDashboard;
      case NotificationType.whatsappAttention:
        return AppRoutes.whatsappConnection;
      case NotificationType.subscriptionActivated:
      case NotificationType.subscriptionExpiring:
      case NotificationType.paymentSuccess:
      case NotificationType.paymentFailed:
        return AppRoutes.paymentHistory;
      case NotificationType.securityAlert:
        return AppRoutes.accountSecurity;
    }
  }

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final rawMeta = json['metadata'];
    return AppNotification(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
      type: NotificationType.fromDb(json['notification_type'] as String?),
      isRead: json['is_read'] as bool? ?? false,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
      relatedRecordId: json['related_record_id'] as String?,
      metadata: rawMeta is Map<String, dynamic>
          ? rawMeta
          : const <String, dynamic>{},
    );
  }
}

/// Payload delivered by FCM for foreground, background, or tap events.
class PushMessagePayload {
  const PushMessagePayload({
    required this.title,
    required this.body,
    required this.type,
    this.notificationId,
    this.relatedRecordId,
    this.data = const {},
  });

  final String title;
  final String body;
  final NotificationType type;
  final String? notificationId;
  final String? relatedRecordId;
  final Map<String, dynamic> data;

  factory PushMessagePayload.fromMap(Map<String, dynamic> map) {
    final dataMap = map['data'] is Map
        ? Map<String, dynamic>.from(map['data'] as Map)
        : map;
    return PushMessagePayload(
      title: map['title'] as String? ??
          dataMap['title'] as String? ??
          'Adsscope Notification',
      body: map['body'] as String? ?? dataMap['body'] as String? ?? '',
      type: NotificationType.fromDb(dataMap['notification_type'] as String?),
      notificationId: dataMap['notification_id'] as String?,
      relatedRecordId: dataMap['related_record_id'] as String?,
      data: dataMap,
    );
  }
}

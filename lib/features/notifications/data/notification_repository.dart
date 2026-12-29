import '../domain/notification_models.dart';

class NotificationRepositoryException implements Exception {
  const NotificationRepositoryException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Contract for reading and managing user notifications and FCM device tokens.
abstract interface class NotificationRepository {
  Future<List<AppNotification>> fetchNotifications();
  Future<void> markAsRead(String notificationId);
  Future<void> markAllAsRead();
  Future<void> deleteNotification(String notificationId);
  Future<void> registerDeviceToken({
    required String token,
    String platform = 'android',
  });
  Future<void> deactivateDeviceToken(String token);
}

/// In-memory sample repository used when Supabase is not initialized or in tests.
/// Starts empty by default so no fake notifications are fabricated.
class SampleNotificationRepository implements NotificationRepository {
  SampleNotificationRepository({
    List<AppNotification>? initialNotifications,
  }) : _items = List<AppNotification>.from(initialNotifications ?? const []);

  final List<AppNotification> _items;
  final Set<String> _registeredTokens = <String>{};

  Set<String> get registeredTokens => Set<String>.unmodifiable(_registeredTokens);

  @override
  Future<List<AppNotification>> fetchNotifications() async {
    final sorted = List<AppNotification>.from(_items)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted;
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    for (var i = 0; i < _items.length; i++) {
      if (_items[i].id == notificationId) {
        _items[i] = _items[i].copyWith(isRead: true);
        break;
      }
    }
  }

  @override
  Future<void> markAllAsRead() async {
    for (var i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(isRead: true);
    }
  }

  @override
  Future<void> deleteNotification(String notificationId) async {
    _items.removeWhere((item) => item.id == notificationId);
  }

  @override
  Future<void> registerDeviceToken({
    required String token,
    String platform = 'android',
  }) async {
    if (token.trim().isNotEmpty) {
      _registeredTokens.add(token.trim());
    }
  }

  @override
  Future<void> deactivateDeviceToken(String token) async {
    _registeredTokens.remove(token.trim());
  }
}

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/notification_repository.dart';
import '../data/push_notification_service.dart';
import '../domain/notification_models.dart';

/// State controller for the in-app Notification Center and FCM push bridge.
class NotificationsController extends ChangeNotifier {
  NotificationsController({
    NotificationRepository? repository,
    PushNotificationService? pushService,
  })  : _repository = repository ?? SampleNotificationRepository(),
        _pushService = pushService ?? StubPushNotificationService();

  final NotificationRepository _repository;
  final PushNotificationService _pushService;

  bool _isLoading = false;
  String? _errorMessage;
  NotificationFilter _filter = NotificationFilter.all;
  List<AppNotification> _notifications = const [];
  String? _currentToken;
  bool _pushPermissionGranted = false;
  PushMessagePayload? _latestForegroundMessage;

  StreamSubscription<String>? _tokenRefreshSub;
  StreamSubscription<PushMessagePayload>? _foregroundSub;
  StreamSubscription<PushMessagePayload>? _backgroundSub;
  StreamSubscription<PushMessagePayload>? _tapSub;
  bool _pushInitialized = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  NotificationFilter get filter => _filter;
  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  String? get currentToken => _currentToken;
  bool get pushPermissionGranted => _pushPermissionGranted;
  PushMessagePayload? get latestForegroundMessage => _latestForegroundMessage;

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  List<AppNotification> get filteredNotifications {
    switch (_filter) {
      case NotificationFilter.all:
        return List.unmodifiable(_notifications);
      case NotificationFilter.unread:
        return List.unmodifiable(
          _notifications.where((n) => !n.isRead).toList(),
        );
      case NotificationFilter.read:
        return List.unmodifiable(
          _notifications.where((n) => n.isRead).toList(),
        );
    }
  }

  void setFilter(NotificationFilter filter) {
    if (_filter == filter) return;
    _filter = filter;
    notifyListeners();
  }

  void clearForegroundBanner() {
    if (_latestForegroundMessage == null) return;
    _latestForegroundMessage = null;
    notifyListeners();
  }

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final items = await _repository.fetchNotifications();
      items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      _notifications = items;
    } on NotificationRepositoryException catch (e) {
      _errorMessage = e.message;
    } catch (_) {
      _errorMessage = 'Unable to load notifications.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markAsRead(String notificationId) async {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index == -1 || _notifications[index].isRead) return;

    await _repository.markAsRead(notificationId);
    final updated = List<AppNotification>.from(_notifications);
    updated[index] = updated[index].copyWith(isRead: true);
    _notifications = updated;
    notifyListeners();
  }

  Future<void> markAllAsRead() async {
    if (unreadCount == 0) return;
    await _repository.markAllAsRead();
    _notifications =
        _notifications.map((n) => n.copyWith(isRead: true)).toList();
    notifyListeners();
  }

  Future<void> deleteNotification(String notificationId) async {
    await _repository.deleteNotification(notificationId);
    _notifications =
        _notifications.where((n) => n.id != notificationId).toList();
    notifyListeners();
  }

  /// Initializes FCM permission, token registration, refresh, and message listeners.
  Future<void> initializePush({
    void Function(String route)? onNavigate,
  }) async {
    if (_pushInitialized) return;
    _pushInitialized = true;

    _pushPermissionGranted = await _pushService.requestPermission();
    final token = await _pushService.getToken();
    if (token != null && token.isNotEmpty) {
      _currentToken = token;
      await _repository.registerDeviceToken(token: token);
    }

    _tokenRefreshSub = _pushService.onTokenRefresh.listen((newToken) async {
      _currentToken = newToken;
      await _repository.registerDeviceToken(token: newToken);
      notifyListeners();
    });

    _foregroundSub = _pushService.onForegroundMessage.listen((payload) {
      _latestForegroundMessage = payload;
      load();
      notifyListeners();
    });

    _backgroundSub = _pushService.onBackgroundMessage.listen((_) {
      load();
    });

    _tapSub = _pushService.onNotificationTap.listen((payload) {
      if (onNavigate != null) {
        onNavigate(AppNotification(
          id: payload.notificationId ?? '',
          userId: '',
          title: payload.title,
          message: payload.body,
          type: payload.type,
          isRead: false,
          createdAt: DateTime.now(),
          relatedRecordId: payload.relatedRecordId,
        ).targetRoute);
      }
    });

    final initial = await _pushService.getInitialMessage();
    if (initial != null && onNavigate != null) {
      onNavigate(AppNotification(
        id: initial.notificationId ?? '',
        userId: '',
        title: initial.title,
        message: initial.body,
        type: initial.type,
        isRead: false,
        createdAt: DateTime.now(),
        relatedRecordId: initial.relatedRecordId,
      ).targetRoute);
    }

    notifyListeners();
  }

  /// Deactivates the current device token and clears local notifications on logout.
  Future<void> cleanupOnLogout() async {
    final token = _currentToken;
    if (token != null && token.isNotEmpty) {
      try {
        await _repository.deactivateDeviceToken(token);
      } catch (_) {
        // Best-effort cleanup during logout.
      }
    }
    await _pushService.deleteToken();
    _currentToken = null;
    _notifications = const [];
    _latestForegroundMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _tokenRefreshSub?.cancel();
    _foregroundSub?.cancel();
    _backgroundSub?.cancel();
    _tapSub?.cancel();
    _pushService.dispose();
    super.dispose();
  }
}

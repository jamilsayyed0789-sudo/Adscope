import 'dart:async';

import 'package:flutter/services.dart';

import '../domain/notification_models.dart';

/// Contract for Android Firebase Cloud Messaging (FCM) push notifications.
abstract interface class PushNotificationService {
  Future<bool> requestPermission();
  Future<String?> getToken();
  Future<void> deleteToken();
  Future<PushMessagePayload?> getInitialMessage();

  Stream<String> get onTokenRefresh;
  Stream<PushMessagePayload> get onForegroundMessage;
  Stream<PushMessagePayload> get onBackgroundMessage;
  Stream<PushMessagePayload> get onNotificationTap;

  void dispose();
}

/// MethodChannel bridge for Android FCM integration.
/// Gracefully returns null/false when Firebase/native FCM is not yet configured.
class MethodChannelPushNotificationService implements PushNotificationService {
  MethodChannelPushNotificationService({
    MethodChannel? channel,
  }) : _channel =
            channel ?? const MethodChannel('com.adsscope.app/push_notifications') {
    _channel.setMethodCallHandler(_handleNativeCall);
  }

  final MethodChannel _channel;

  final StreamController<String> _tokenRefreshController =
      StreamController<String>.broadcast();
  final StreamController<PushMessagePayload> _foregroundController =
      StreamController<PushMessagePayload>.broadcast();
  final StreamController<PushMessagePayload> _backgroundController =
      StreamController<PushMessagePayload>.broadcast();
  final StreamController<PushMessagePayload> _tapController =
      StreamController<PushMessagePayload>.broadcast();

  @override
  Stream<String> get onTokenRefresh => _tokenRefreshController.stream;

  @override
  Stream<PushMessagePayload> get onForegroundMessage =>
      _foregroundController.stream;

  @override
  Stream<PushMessagePayload> get onBackgroundMessage =>
      _backgroundController.stream;

  @override
  Stream<PushMessagePayload> get onNotificationTap => _tapController.stream;

  Future<dynamic> _handleNativeCall(MethodCall call) async {
    switch (call.method) {
      case 'onTokenRefresh':
        final token = call.arguments as String?;
        if (token != null && token.trim().isNotEmpty) {
          _tokenRefreshController.add(token.trim());
        }
      case 'onForegroundMessage':
        if (call.arguments is Map) {
          _foregroundController.add(
            PushMessagePayload.fromMap(
              Map<String, dynamic>.from(call.arguments as Map),
            ),
          );
        }
      case 'onBackgroundMessage':
        if (call.arguments is Map) {
          _backgroundController.add(
            PushMessagePayload.fromMap(
              Map<String, dynamic>.from(call.arguments as Map),
            ),
          );
        }
      case 'onNotificationTap':
        if (call.arguments is Map) {
          _tapController.add(
            PushMessagePayload.fromMap(
              Map<String, dynamic>.from(call.arguments as Map),
            ),
          );
        }
    }
    return null;
  }

  @override
  Future<bool> requestPermission() async {
    try {
      final granted = await _channel.invokeMethod<bool>('requestPermission');
      return granted ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<String?> getToken() async {
    try {
      final token = await _channel.invokeMethod<String>('getToken');
      if (token == null || token.trim().isEmpty) return null;
      return token.trim();
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<void> deleteToken() async {
    try {
      await _channel.invokeMethod<void>('deleteToken');
    } on MissingPluginException {
      // Native FCM bridge not configured yet.
    } on PlatformException {
      // Ignore cleanup errors on unconfigured devices.
    }
  }

  @override
  Future<PushMessagePayload?> getInitialMessage() async {
    try {
      final map = await _channel.invokeMethod<Map<dynamic, dynamic>>(
        'getInitialMessage',
      );
      if (map == null) return null;
      return PushMessagePayload.fromMap(Map<String, dynamic>.from(map));
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  @override
  void dispose() {
    _channel.setMethodCallHandler(null);
    _tokenRefreshController.close();
    _foregroundController.close();
    _backgroundController.close();
    _tapController.close();
  }
}

/// Test/offline stub implementation of [PushNotificationService].
class StubPushNotificationService implements PushNotificationService {
  StubPushNotificationService({
    this.permissionGranted = true,
    this.initialToken,
    this.initialMessage,
  });

  final bool permissionGranted;
  String? initialToken;
  PushMessagePayload? initialMessage;

  final StreamController<String> _tokenRefreshController =
      StreamController<String>.broadcast();
  final StreamController<PushMessagePayload> _foregroundController =
      StreamController<PushMessagePayload>.broadcast();
  final StreamController<PushMessagePayload> _backgroundController =
      StreamController<PushMessagePayload>.broadcast();
  final StreamController<PushMessagePayload> _tapController =
      StreamController<PushMessagePayload>.broadcast();

  @override
  Stream<String> get onTokenRefresh => _tokenRefreshController.stream;

  @override
  Stream<PushMessagePayload> get onForegroundMessage =>
      _foregroundController.stream;

  @override
  Stream<PushMessagePayload> get onBackgroundMessage =>
      _backgroundController.stream;

  @override
  Stream<PushMessagePayload> get onNotificationTap => _tapController.stream;

  void emitTokenRefresh(String token) => _tokenRefreshController.add(token);
  void emitForegroundMessage(PushMessagePayload payload) =>
      _foregroundController.add(payload);
  void emitBackgroundMessage(PushMessagePayload payload) =>
      _backgroundController.add(payload);
  void emitNotificationTap(PushMessagePayload payload) =>
      _tapController.add(payload);

  @override
  Future<bool> requestPermission() async => permissionGranted;

  @override
  Future<String?> getToken() async => initialToken;

  @override
  Future<void> deleteToken() async {
    initialToken = null;
  }

  @override
  Future<PushMessagePayload?> getInitialMessage() async => initialMessage;

  @override
  void dispose() {
    _tokenRefreshController.close();
    _foregroundController.close();
    _backgroundController.close();
    _tapController.close();
  }
}

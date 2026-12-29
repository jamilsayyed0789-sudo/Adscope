import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/services/supabase_service.dart';
import '../../../core/utils/network_timeout.dart';
import '../domain/notification_models.dart';
import 'notification_repository.dart';

/// Supabase-backed implementation of [NotificationRepository].
/// All queries are scoped to the authenticated user and enforced by RLS.
class SupabaseNotificationRepository implements NotificationRepository {
  SupabaseNotificationRepository({SupabaseClient? client})
      : _overrideClient = client;

  final SupabaseClient? _overrideClient;

  SupabaseClient get _client => _overrideClient ?? SupabaseService.client;

  String get _userId {
    final user = _client.auth.currentUser;
    if (user == null) {
      throw const NotificationRepositoryException(
        'Please sign in to access notifications.',
      );
    }
    return user.id;
  }

  @override
  Future<List<AppNotification>> fetchNotifications() async {
    try {
      final rows = await withNetworkTimeout(
        _client
            .from('notifications')
            .select()
            .eq('user_id', _userId)
            .order('created_at', ascending: false)
            .limit(100),
        message: 'Loading notifications timed out. Please try again.',
      );

      return (rows as List<dynamic>)
          .map((row) => AppNotification.fromJson(row as Map<String, dynamic>))
          .toList();
    } on TimeoutException catch (e) {
      throw NotificationRepositoryException(
        e.message ?? 'Loading notifications timed out. Please try again.',
      );
    } on PostgrestException catch (e) {
      throw NotificationRepositoryException(e.message);
    }
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    try {
      await _client
          .from('notifications')
          .update({'is_read': true})
          .eq('id', notificationId)
          .eq('user_id', _userId);
    } on PostgrestException catch (e) {
      throw NotificationRepositoryException(e.message);
    }
  }

  @override
  Future<void> markAllAsRead() async {
    try {
      await _client
          .from('notifications')
          .update({'is_read': true})
          .eq('user_id', _userId)
          .eq('is_read', false);
    } on PostgrestException catch (e) {
      throw NotificationRepositoryException(e.message);
    }
  }

  @override
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _client
          .from('notifications')
          .delete()
          .eq('id', notificationId)
          .eq('user_id', _userId);
    } on PostgrestException catch (e) {
      throw NotificationRepositoryException(e.message);
    }
  }

  @override
  Future<void> registerDeviceToken({
    required String token,
    String platform = 'android',
  }) async {
    final trimmed = token.trim();
    if (trimmed.isEmpty) return;

    try {
      await _client.from('device_tokens').upsert(
        {
          'user_id': _userId,
          'fcm_token': trimmed,
          'platform': platform,
          'is_active': true,
          'last_seen_at': DateTime.now().toUtc().toIso8601String(),
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        },
        onConflict: 'user_id,fcm_token',
      );
    } on PostgrestException catch (e) {
      throw NotificationRepositoryException(e.message);
    }
  }

  @override
  Future<void> deactivateDeviceToken(String token) async {
    final trimmed = token.trim();
    if (trimmed.isEmpty) return;

    final user = _client.auth.currentUser;
    if (user == null) return;

    try {
      await _client
          .from('device_tokens')
          .update({
            'is_active': false,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('user_id', user.id)
          .eq('fcm_token', trimmed);
    } on PostgrestException catch (e) {
      throw NotificationRepositoryException(e.message);
    }
  }
}

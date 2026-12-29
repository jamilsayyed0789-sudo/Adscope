import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../../core/services/supabase_service.dart';
import '../../automations/domain/unified_automation_models.dart';
import '../domain/activity_models.dart';
import 'activity_repository.dart';

/// Supabase-backed Activity History repository reading `public.activity_logs`
/// with range-based pagination and RLS-enforced user isolation.
class SupabaseActivityRepository implements ActivityRepository {
  SupabaseActivityRepository({this.client});

  final sb.SupabaseClient? client;

  sb.SupabaseClient get _supabase => client ?? SupabaseService.client;

  @override
  Future<List<ActivityRecord>> fetchActivityLogs() async {
    final page = await fetchActivityPage(page: 0, pageSize: 20);
    return page.items;
  }

  @override
  Future<ActivityPage> fetchActivityPage({
    int page = 0,
    int pageSize = 20,
    UnifiedChannel? channel,
    ActivityExecutionStatus? status,
    ActivityDateRange dateRange = ActivityDateRange.allTime,
    String searchQuery = '',
    ActivitySortOrder sortOrder = ActivitySortOrder.newestFirst,
  }) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) {
      return const ActivityPage(items: [], hasMore: false);
    }

    try {
      var query = _supabase
          .from('activity_logs')
          .select(
            'id, automation_id, channel, event_type, event_description, '
            'execution_status, external_reference_id, error_code, metadata, created_at',
          )
          .eq('user_id', userId);

      if (channel != null) {
        final dbChannel = switch (channel) {
          UnifiedChannel.sms => 'SMS',
          UnifiedChannel.whatsapp => 'WhatsApp',
          UnifiedChannel.call => 'Call',
        };
        query = query.eq('channel', dbChannel);
      }

      if (status != null) {
        final dbStatus = switch (status) {
          ActivityExecutionStatus.successful => 'success',
          ActivityExecutionStatus.failed => 'failed',
          ActivityExecutionStatus.pending => 'pending',
          ActivityExecutionStatus.skipped => 'skipped',
        };
        query = query.eq('execution_status', dbStatus);
      }

      if (dateRange == ActivityDateRange.today) {
        final now = DateTime.now();
        final startOfDay =
            DateTime(now.year, now.month, now.day).toUtc().toIso8601String();
        query = query.gte('created_at', startOfDay);
      } else if (dateRange == ActivityDateRange.last7Days) {
        final cutoff = DateTime.now()
            .subtract(const Duration(days: 7))
            .toUtc()
            .toIso8601String();
        query = query.gte('created_at', cutoff);
      }

      final q = searchQuery.trim();
      if (q.isNotEmpty) {
        query = query.or('event_type.ilike.%$q%,event_description.ilike.%$q%');
      }

      final from = page * pageSize;
      final to = from + pageSize; // fetch +1 to determine hasMore cleanly

      final rows = await query
          .order(
            'created_at',
            ascending: sortOrder == ActivitySortOrder.oldestFirst,
          )
          .range(from, to);

      final hasMore = rows.length > pageSize;
      final slice = hasMore ? rows.take(pageSize) : rows;
      final items = slice.map(_mapRow).toList();

      return ActivityPage(items: items, hasMore: hasMore);
    } catch (_) {
      return const ActivityPage(items: [], hasMore: false);
    }
  }

  ActivityRecord _mapRow(Map<String, dynamic> row) {
    final channel = switch ((row['channel'] as String? ?? 'SMS').toLowerCase()) {
      'whatsapp' => UnifiedChannel.whatsapp,
      'call' => UnifiedChannel.call,
      _ => UnifiedChannel.sms,
    };
    final status = switch (row['execution_status'] as String? ?? '') {
      'success' => ActivityExecutionStatus.successful,
      'failed' => ActivityExecutionStatus.failed,
      'skipped' => ActivityExecutionStatus.skipped,
      _ => ActivityExecutionStatus.pending,
    };
    final meta = row['metadata'] is Map
        ? Map<String, dynamic>.from(row['metadata'] as Map)
        : const <String, dynamic>{};
    final createdAt =
        DateTime.tryParse(row['created_at'] as String? ?? '')?.toLocal() ??
            DateTime.now();
    final timeLabel =
        '${createdAt.day.toString().padLeft(2, '0')}/${createdAt.month.toString().padLeft(2, '0')}/${createdAt.year} ${createdAt.hour.toString().padLeft(2, '0')}:${createdAt.minute.toString().padLeft(2, '0')}';

    return ActivityRecord(
      eventId: row['id'] as String,
      automationId: row['automation_id'] as String?,
      channel: channel,
      eventType: (row['event_type'] as String?) ?? 'Automation Event',
      maskedCustomerNumber: (meta['masked_phone'] as String?) ?? '••••',
      triggerDescription: (row['event_description'] as String?) ?? '',
      automatedResponse: (meta['response_action'] as String?) ??
          (row['event_description'] as String? ?? ''),
      ruleName: (meta['rule_name'] as String?) ?? channel.name.toUpperCase(),
      timestamp: createdAt,
      timestampLabel: timeLabel,
      status: status,
      failureReason: meta['error_description'] as String?,
      externalReferenceId: row['external_reference_id'] as String?,
      errorCode: row['error_code'] as String?,
    );
  }
}

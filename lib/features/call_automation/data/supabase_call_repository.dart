import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../../core/services/supabase_service.dart';
import '../domain/call_models.dart';
import 'call_repository.dart';

/// Supabase-backed repository for Call automations (`automations` +
/// `automation_rules`) and call history (`call_logs`).
class SupabaseCallRepository implements CallRepository {
  SupabaseCallRepository({this.client});

  final sb.SupabaseClient? client;

  sb.SupabaseClient get _supabase => client ?? SupabaseService.client;

  String? get _userId => _supabase.auth.currentUser?.id;

  Future<String?> _findBusinessId(String userId) async {
    final row = await _supabase
        .from('businesses')
        .select('id')
        .eq('user_id', userId)
        .limit(1)
        .maybeSingle();
    return row?['id'] as String?;
  }

  @override
  Future<CallDashboardStats> fetchStats() async {
    final userId = _userId;
    if (userId == null) {
      return const CallDashboardStats(
        totalCallEvents: 0,
        successfulActions: 0,
        failedActions: 0,
      );
    }

    try {
      final rows = await _supabase
          .from('call_logs')
          .select('action_status')
          .eq('user_id', userId);

      var successful = 0;
      var failed = 0;
      for (final row in rows) {
        final status = row['action_status'] as String? ?? '';
        if (status == 'successful') successful++;
        if (status == 'failed') failed++;
      }

      return CallDashboardStats(
        totalCallEvents: rows.length,
        successfulActions: successful,
        failedActions: failed,
      );
    } catch (_) {
      return const CallDashboardStats(
        totalCallEvents: 0,
        successfulActions: 0,
        failedActions: 0,
      );
    }
  }

  @override
  Future<List<CallAutomationRule>> fetchRules() async {
    final userId = _userId;
    if (userId == null) return const [];

    try {
      final rows = await _supabase
          .from('automations')
          .select('*, automation_rules(*)')
          .eq('user_id', userId)
          .eq('automation_type', 'Call')
          .order('created_at', ascending: false);

      return rows.map((row) {
        final rules = (row['automation_rules'] as List?) ?? const [];
        final first =
            rules.isNotEmpty ? Map<String, dynamic>.from(rules.first as Map) : null;
        final cond = first?['conditions'] is Map
            ? Map<String, dynamic>.from(first!['conditions'] as Map)
            : const <String, dynamic>{};
        final schedule = first?['schedule_settings'] is Map
            ? Map<String, dynamic>.from(first!['schedule_settings'] as Map)
            : const <String, dynamic>{};

        final eventType = _fromDbTrigger(first?['trigger_type'] as String? ?? '');
        final responseChannel =
            (first?['response_type'] as String?) == 'whatsapp_template'
                ? CallResponseChannel.whatsappTemplate
                : CallResponseChannel.smsReply;

        return CallAutomationRule(
          id: row['id'] as String,
          name: (row['automation_name'] as String?) ?? 'Call Rule',
          eventType: eventType,
          responseChannel: responseChannel,
          responseMessage: (first?['response_content'] as String?) ?? '',
          isActive: row['is_enabled'] as bool? ?? true,
          delaySeconds: (cond['delay_seconds'] as int?) ?? 5,
          onlyUnknownNumbers: (cond['only_unknown_numbers'] as bool?) ?? false,
          businessHoursOnly:
              (schedule['working_hours_only'] as bool?) ?? false,
          triggersCount: row['success_executions'] as int? ?? 0,
        );
      }).toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<List<CallEventLog>> fetchEventHistory() async {
    final userId = _userId;
    if (userId == null) return const [];

    try {
      final rows = await _supabase
          .from('call_logs')
          .select(
            'id, phone_number, call_event_type, event_timestamp, action_status, response_action, failure_reason',
          )
          .eq('user_id', userId)
          .order('event_timestamp', ascending: false)
          .limit(50);

      return rows.map((row) {
        final status = switch (row['action_status'] as String? ?? '') {
          'successful' => CallHistoryStatus.successful,
          'failed' => CallHistoryStatus.failed,
          _ => CallHistoryStatus.skipped,
        };
        final eventTime =
            DateTime.tryParse(row['event_timestamp'] as String? ?? '')?.toLocal();
        final timeLabel = eventTime == null
            ? 'Recent'
            : '${eventTime.day.toString().padLeft(2, '0')}/${eventTime.month.toString().padLeft(2, '0')} ${eventTime.hour.toString().padLeft(2, '0')}:${eventTime.minute.toString().padLeft(2, '0')}';

        return CallEventLog(
          id: row['id'] as String,
          maskedNumber: (row['phone_number'] as String?) ?? 'Unknown',
          eventType: _fromDbEventType(row['call_event_type'] as String? ?? ''),
          dateTimeLabel: timeLabel,
          responseAction: (row['response_action'] as String?) ?? 'None',
          status: status,
          failureReason: row['failure_reason'] as String?,
        );
      }).toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<CallAutomationRule> saveRule(CallAutomationRule rule) async {
    final userId = _userId;
    if (userId == null) return rule;
    final businessId = await _findBusinessId(userId);
    if (businessId == null) return rule;

    final dbTrigger = _toDbTrigger(rule.eventType);
    final responseType =
        rule.responseChannel == CallResponseChannel.whatsappTemplate
            ? 'whatsapp_template'
            : 'sms_auto_reply';
    final conditions = <String, dynamic>{
      'delay_seconds': rule.delaySeconds,
      'only_unknown_numbers': rule.onlyUnknownNumbers,
    };
    final scheduleSettings = <String, dynamic>{
      'working_hours_only': rule.businessHoursOnly,
    };

    final isExistingUuid = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    ).hasMatch(rule.id);

    if (isExistingUuid) {
      await _supabase
          .from('automations')
          .update({
            'automation_name': rule.name.trim(),
            'is_enabled': rule.isActive,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', rule.id)
          .eq('user_id', userId);

      final existingRules = await _supabase
          .from('automation_rules')
          .select('id')
          .eq('automation_id', rule.id)
          .limit(1);

      if (existingRules.isNotEmpty) {
        await _supabase
            .from('automation_rules')
            .update({
              'trigger_type': dbTrigger,
              'conditions': conditions,
              'response_type': responseType,
              'response_content': rule.responseMessage.trim(),
              'schedule_settings': scheduleSettings,
              'is_enabled': rule.isActive,
              'updated_at': DateTime.now().toUtc().toIso8601String(),
            })
            .eq('id', existingRules.first['id'] as String);
      }
      return rule;
    }

    final insertedAuto = await _supabase
        .from('automations')
        .insert({
          'user_id': userId,
          'business_id': businessId,
          'automation_name': rule.name.trim(),
          'automation_type': 'Call',
          'is_enabled': rule.isActive,
        })
        .select('id')
        .single();

    final newId = insertedAuto['id'] as String;
    await _supabase.from('automation_rules').insert({
      'automation_id': newId,
      'trigger_type': dbTrigger,
      'conditions': conditions,
      'response_type': responseType,
      'response_content': rule.responseMessage.trim(),
      'schedule_settings': scheduleSettings,
      'is_enabled': rule.isActive,
    });

    return CallAutomationRule(
      id: newId,
      name: rule.name,
      eventType: rule.eventType,
      responseChannel: rule.responseChannel,
      responseMessage: rule.responseMessage,
      isActive: rule.isActive,
      delaySeconds: rule.delaySeconds,
      onlyUnknownNumbers: rule.onlyUnknownNumbers,
      businessHoursOnly: rule.businessHoursOnly,
      triggersCount: rule.triggersCount,
    );
  }

  @override
  Future<void> toggleRule(String id, bool isActive) async {
    final userId = _userId;
    if (userId == null) return;
    await _supabase
        .from('automations')
        .update({
          'is_enabled': isActive,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', id)
        .eq('user_id', userId);
  }

  @override
  Future<void> deleteRule(String id) async {
    final userId = _userId;
    if (userId == null) return;
    await _supabase
        .from('automations')
        .delete()
        .eq('id', id)
        .eq('user_id', userId);
  }

  @override
  Future<void> logCallEvent(
    CallEventLog log, {
    String? automationId,
    DateTime? occurredAt,
  }) async {
    final userId = _userId;
    if (userId == null) return;

    final statusDb = switch (log.status) {
      CallHistoryStatus.successful => 'successful',
      CallHistoryStatus.failed => 'failed',
      CallHistoryStatus.skipped => 'skipped',
    };

    try {
      await _supabase.from('call_logs').insert({
        'user_id': userId,
        'automation_id': automationId,
        'phone_number': log.maskedNumber,
        'call_event_type': _toDbEventType(log.eventType),
        'event_timestamp': (occurredAt ?? DateTime.now()).toUtc().toIso8601String(),
        'action_status': statusDb,
        'response_action': log.responseAction,
        'failure_reason': log.failureReason,
      });
    } catch (_) {
      // Keep UI responsive if remote logging fails.
    }
  }

  String _toDbTrigger(CallEventType type) => switch (type) {
        CallEventType.incomingCall => 'incoming_call',
        CallEventType.missedCall || CallEventType.unansweredCall => 'missed_call',
        CallEventType.rejectedCall => 'rejected_call',
        CallEventType.outgoingCall => 'outgoing_call',
      };

  CallEventType _fromDbTrigger(String raw) => switch (raw) {
        'incoming_call' => CallEventType.incomingCall,
        'rejected_call' => CallEventType.rejectedCall,
        'outgoing_call' => CallEventType.outgoingCall,
        _ => CallEventType.missedCall,
      };

  String _toDbEventType(CallEventType type) => switch (type) {
        CallEventType.incomingCall => 'incoming',
        CallEventType.missedCall => 'missed',
        CallEventType.rejectedCall => 'rejected',
        CallEventType.outgoingCall => 'outgoing',
        CallEventType.unansweredCall => 'unanswered',
      };

  CallEventType _fromDbEventType(String raw) => switch (raw) {
        'incoming' => CallEventType.incomingCall,
        'rejected' => CallEventType.rejectedCall,
        'outgoing' => CallEventType.outgoingCall,
        'unanswered' => CallEventType.unansweredCall,
        _ => CallEventType.missedCall,
      };
}

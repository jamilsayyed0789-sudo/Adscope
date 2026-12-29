import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../../core/services/supabase_service.dart';
import '../domain/sms_models.dart';
import 'sms_repository.dart';

/// Supabase-backed repository for SMS automations (`automations` +
/// `automation_rules`) and execution logs (`sms_logs`).
class SupabaseSmsRepository implements SmsRepository {
  SupabaseSmsRepository({this.client});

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
  Future<SmsDashboardStats> fetchStats() async {
    final userId = _userId;
    if (userId == null) {
      return const SmsDashboardStats(
        smsSent: 0,
        monthlyLimit: 500,
        successfulReplies: 0,
        failedReplies: 0,
      );
    }

    try {
      final logs = await _supabase
          .from('sms_logs')
          .select('message_status, message_direction')
          .eq('user_id', userId);

      var sent = 0;
      var successful = 0;
      var failed = 0;
      for (final row in logs) {
        final dir = row['message_direction'] as String? ?? 'outbound';
        final status = row['message_status'] as String? ?? '';
        if (dir == 'outbound') sent++;
        if (status == 'successful') successful++;
        if (status == 'failed') failed++;
      }

      return SmsDashboardStats(
        smsSent: sent,
        monthlyLimit: 500,
        successfulReplies: successful,
        failedReplies: failed,
      );
    } catch (_) {
      return const SmsDashboardStats(
        smsSent: 0,
        monthlyLimit: 500,
        successfulReplies: 0,
        failedReplies: 0,
      );
    }
  }

  @override
  Future<List<SmsAutomationRule>> fetchRules() async {
    final userId = _userId;
    if (userId == null) return const [];

    try {
      final rows = await _supabase
          .from('automations')
          .select('*, automation_rules(*)')
          .eq('user_id', userId)
          .eq('automation_type', 'SMS')
          .order('created_at', ascending: false);

      return rows.map((row) {
        final rules = (row['automation_rules'] as List?) ?? const [];
        final firstRule =
            rules.isNotEmpty ? Map<String, dynamic>.from(rules.first as Map) : null;
        final cond = firstRule?['conditions'] is Map
            ? Map<String, dynamic>.from(firstRule!['conditions'] as Map)
            : const <String, dynamic>{};
        final schedule = firstRule?['schedule_settings'] is Map
            ? Map<String, dynamic>.from(firstRule!['schedule_settings'] as Map)
            : const <String, dynamic>{};

        final matchMode = (cond['match_mode'] as String?) ?? 'any';
        final keywords =
            (cond['keywords'] as List?)?.cast<String>() ?? const <String>[];
        final workingHoursOnly =
            (schedule['working_hours_only'] as bool?) ?? false;

        final trigger = matchMode == 'keyword'
            ? SmsTriggerType.keywordMatch
            : (workingHoursOnly
                ? SmsTriggerType.businessHours
                : SmsTriggerType.incomingSms);

        return SmsAutomationRule(
          id: row['id'] as String,
          name: (row['automation_name'] as String?) ?? 'SMS Rule',
          description: (row['description'] as String?) ?? '',
          triggerType: trigger,
          replyMessage: (firstRule?['response_content'] as String?) ?? '',
          isActive: row['is_enabled'] as bool? ?? true,
          repliesCount: row['success_executions'] as int? ?? 0,
          keyword: keywords.join(', '),
          matchCondition: (cond['exact'] as bool? ?? false)
              ? SmsMatchCondition.exactMatch
              : SmsMatchCondition.contains,
          caseSensitive: cond['case_sensitive'] as bool? ?? false,
          startTime: (schedule['start_time'] as String?) ?? '10:00',
          endTime: (schedule['end_time'] as String?) ?? '20:30',
        );
      }).toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<List<SmsActivityLog>> fetchActivityLogs() async {
    final userId = _userId;
    if (userId == null) return const [];

    try {
      final rows = await _supabase
          .from('sms_logs')
          .select('id, sender_number, message_direction, message_status, failure_reason, created_at')
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(50);

      return rows.map((row) {
        final statusRaw = row['message_status'] as String? ?? 'pending';
        final status = switch (statusRaw) {
          'successful' => SmsActivityStatus.successful,
          'failed' => SmsActivityStatus.failed,
          _ => SmsActivityStatus.pending,
        };
        final createdAt =
            DateTime.tryParse(row['created_at'] as String? ?? '')?.toLocal();
        final timeLabel = createdAt == null
            ? 'Recent'
            : '${createdAt.day.toString().padLeft(2, '0')}/${createdAt.month.toString().padLeft(2, '0')} ${createdAt.hour.toString().padLeft(2, '0')}:${createdAt.minute.toString().padLeft(2, '0')}';

        return SmsActivityLog(
          id: row['id'] as String,
          ruleName: 'SMS Automation',
          maskedCustomerNumber:
              (row['sender_number'] as String?) ?? '••••',
          receivedMessage: (row['message_direction'] as String?) == 'inbound'
              ? 'Incoming SMS event'
              : 'Outgoing SMS reply',
          automatedReply:
              (row['failure_reason'] as String?) ?? 'Status: $statusRaw',
          dateTimeLabel: timeLabel,
          status: status,
        );
      }).toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<SmsAutomationRule> saveRule(SmsAutomationRule rule) async {
    final userId = _userId;
    if (userId == null) return rule;
    final businessId = await _findBusinessId(userId);
    if (businessId == null) return rule;

    final conditions = <String, dynamic>{
      'match_mode':
          rule.triggerType == SmsTriggerType.keywordMatch ? 'keyword' : 'any',
      if (rule.triggerType == SmsTriggerType.keywordMatch)
        'keywords': rule.keyword
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
      'exact': rule.matchCondition == SmsMatchCondition.exactMatch,
      'case_sensitive': rule.caseSensitive,
    };
    final scheduleSettings = <String, dynamic>{
      'working_hours_only': rule.triggerType == SmsTriggerType.businessHours,
      'start_time': rule.startTime,
      'end_time': rule.endTime,
    };

    final isExistingUuid = RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    ).hasMatch(rule.id);

    if (isExistingUuid) {
      await _supabase
          .from('automations')
          .update({
            'automation_name': rule.name.trim(),
            'description': rule.description.trim(),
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
              'trigger_type': 'incoming_sms',
              'conditions': conditions,
              'response_type': 'sms_auto_reply',
              'response_content': rule.replyMessage.trim(),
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
          'automation_type': 'SMS',
          'description': rule.description.trim(),
          'is_enabled': rule.isActive,
        })
        .select('id')
        .single();

    final newId = insertedAuto['id'] as String;
    await _supabase.from('automation_rules').insert({
      'automation_id': newId,
      'trigger_type': 'incoming_sms',
      'conditions': conditions,
      'response_type': 'sms_auto_reply',
      'response_content': rule.replyMessage.trim(),
      'schedule_settings': scheduleSettings,
      'is_enabled': rule.isActive,
    });

    return SmsAutomationRule(
      id: newId,
      name: rule.name,
      description: rule.description,
      triggerType: rule.triggerType,
      replyMessage: rule.replyMessage,
      isActive: rule.isActive,
      repliesCount: rule.repliesCount,
      keyword: rule.keyword,
      matchCondition: rule.matchCondition,
      caseSensitive: rule.caseSensitive,
      startTime: rule.startTime,
      endTime: rule.endTime,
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
  Future<void> logExecution(
    SmsActivityLog log, {
    String? automationId,
    String direction = 'outbound',
    String? failureReason,
  }) async {
    final userId = _userId;
    if (userId == null) return;

    final statusDb = switch (log.status) {
      SmsActivityStatus.successful => 'successful',
      SmsActivityStatus.delivered => 'successful',
      SmsActivityStatus.pending => 'pending',
      SmsActivityStatus.failed => 'failed',
    };

    try {
      await _supabase.from('sms_logs').insert({
        'user_id': userId,
        'automation_id': automationId,
        'sender_number': log.maskedCustomerNumber,
        'message_direction': direction,
        'message_status': statusDb,
        'failure_reason': failureReason ?? log.failureReason,
        if (log.selectedSimLabel != null)
          'selected_sim_label': log.selectedSimLabel,
      });
    } catch (_) {
      // Avoid crashing UI on log write error; history remains consistent locally.
    }
  }

  @override
  Future<SmsAutoReplySettings> fetchAutoReplySettings() async {
    final userId = _userId;
    if (userId == null) return const SmsAutoReplySettings();
    try {
      final row = await _supabase
          .from('sms_auto_reply_settings')
          .select()
          .eq('user_id', userId)
          .maybeSingle();
      if (row == null) return const SmsAutoReplySettings();

      final hours = row['working_hours'] is Map<String, dynamic>
          ? row['working_hours'] as Map<String, dynamic>
          : const <String, dynamic>{};
      final rawDays = hours['active_days'] as List<dynamic>?;

      return SmsAutoReplySettings(
        autoReplyEnabled: row['auto_reply_enabled'] as bool? ?? false,
        defaultReply: (row['default_reply'] as String?) ??
            const SmsAutoReplySettings().defaultReply,
        selectedSimSubscriptionId:
            (row['selected_sim_subscription_id'] as num?)?.toInt(),
        selectedSimLabel: row['selected_sim_label'] as String?,
        dailyLimit: (row['daily_limit'] as num?)?.toInt() ?? 100,
        monthlyLimit: (row['monthly_limit'] as num?)?.toInt() ?? 500,
        workingHoursStart: (hours['start'] as String?) ?? '09:00',
        workingHoursEnd: (hours['end'] as String?) ?? '21:00',
        activeDays: rawDays != null
            ? rawDays.map((e) => (e as num).toInt()).toList()
            : const [1, 2, 3, 4, 5, 6, 7],
      );
    } catch (_) {
      // Graceful fallback when Supabase is unreachable or migration pending.
      return const SmsAutoReplySettings();
    }
  }

  @override
  Future<SmsAutoReplySettings> saveAutoReplySettings(
    SmsAutoReplySettings settings,
    List<SmsAutomationRule> rules,
  ) async {
    final userId = _userId;
    if (userId == null) return settings;
    try {
      await _supabase.from('sms_auto_reply_settings').upsert({
        'user_id': userId,
        'auto_reply_enabled': settings.autoReplyEnabled,
        'default_reply': settings.defaultReply,
        'selected_sim_subscription_id': settings.selectedSimSubscriptionId,
        'selected_sim_label': settings.selectedSimLabel,
        'daily_limit': settings.dailyLimit,
        'monthly_limit': settings.monthlyLimit,
        'working_hours': {
          'start': settings.workingHoursStart,
          'end': settings.workingHoursEnd,
          'active_days': settings.activeDays,
        },
        'keyword_rules': rules
            .where((r) => r.triggerType == SmsTriggerType.keywordMatch)
            .map((r) => {
                  'keyword': r.keyword,
                  'reply_message': r.replyMessage,
                  'is_active': r.isActive,
                })
            .toList(),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });
    } catch (_) {
      // Keep local settings if remote sync fails.
    }
    return settings;
  }
}

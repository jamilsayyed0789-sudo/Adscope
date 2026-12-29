import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../../core/services/supabase_service.dart';
import '../domain/whatsapp_models.dart';
import 'whatsapp_repository.dart';

/// Supabase-backed WhatsApp repository reading `automations` (`WhatsApp`),
/// `automation_rules`, and `whatsapp_logs`. Never accesses Meta tokens.
class SupabaseWhatsappRepository implements WhatsappRepository {
  SupabaseWhatsappRepository({this.client});

  final sb.SupabaseClient? client;

  sb.SupabaseClient get _supabase => client ?? SupabaseService.client;
  final SampleWhatsappRepository _templateFallback = SampleWhatsappRepository();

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
  Future<WhatsappUsageSummary> fetchUsageSummary() async {
    final userId = _userId;
    if (userId == null) {
      return const WhatsappUsageSummary(
        totalMessages: 0,
        successfulReplies: 0,
        failedMessages: 0,
        serviceMessages: 0,
        utilityMessages: 0,
        marketingMessages: 0,
        estimatedChargesLabel: '₹ 0.00',
      );
    }

    try {
      final rows = await _supabase
          .from('whatsapp_logs')
          .select('message_status, template_category')
          .eq('user_id', userId);

      var successful = 0;
      var failed = 0;
      var service = 0;
      var utility = 0;
      var marketing = 0;

      for (final row in rows) {
        final status = row['message_status'] as String? ?? '';
        final cat = row['template_category'] as String? ?? 'service';
        if (status == 'failed') {
          failed++;
        } else {
          successful++;
        }
        if (cat == 'utility') {
          utility++;
        } else if (cat == 'marketing') {
          marketing++;
        } else {
          service++;
        }
      }

      return WhatsappUsageSummary(
        totalMessages: rows.length,
        successfulReplies: successful,
        failedMessages: failed,
        serviceMessages: service,
        utilityMessages: utility,
        marketingMessages: marketing,
        estimatedChargesLabel: 'Backend billing pending',
      );
    } catch (_) {
      return const WhatsappUsageSummary(
        totalMessages: 0,
        successfulReplies: 0,
        failedMessages: 0,
        serviceMessages: 0,
        utilityMessages: 0,
        marketingMessages: 0,
        estimatedChargesLabel: '₹ 0.00',
      );
    }
  }

  @override
  Future<List<WhatsappAutomationRule>> fetchRules() async {
    final userId = _userId;
    if (userId == null) return const [];

    try {
      final rows = await _supabase
          .from('automations')
          .select('*, automation_rules(*)')
          .eq('user_id', userId)
          .eq('automation_type', 'WhatsApp')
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

        final matchMode = (cond['match_mode'] as String?) ?? 'any';
        final keywords =
            (cond['keywords'] as List?)?.cast<String>() ?? const <String>[];
        final workingHoursOnly =
            (schedule['working_hours_only'] as bool?) ?? false;

        final trigger = matchMode == 'keyword'
            ? WhatsappTriggerType.keywordMatch
            : (workingHoursOnly
                ? WhatsappTriggerType.businessHours
                : WhatsappTriggerType.incomingMessage);

        return WhatsappAutomationRule(
          id: row['id'] as String,
          name: (row['automation_name'] as String?) ?? 'WhatsApp Rule',
          description: (row['description'] as String?) ?? '',
          triggerType: trigger,
          replyText: (first?['response_content'] as String?) ?? '',
          isActive: row['is_enabled'] as bool? ?? true,
          keyword: keywords.join(', '),
          templateName: cond['template_name'] as String?,
          repliesCount: row['success_executions'] as int? ?? 0,
        );
      }).toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<List<WhatsappTemplate>> fetchTemplates() =>
      _templateFallback.fetchTemplates();

  @override
  Future<List<WhatsappMessageLog>> fetchMessageHistory() async {
    final userId = _userId;
    if (userId == null) return const [];

    try {
      final rows = await _supabase
          .from('whatsapp_logs')
          .select('id, customer_phone_masked, message_type, template_name, message_status, error_message, created_at')
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(50);

      return rows.map((row) {
        final status = switch (row['message_status'] as String? ?? '') {
          'read' => WhatsappMessageStatus.read,
          'delivered' => WhatsappMessageStatus.delivered,
          'failed' => WhatsappMessageStatus.failed,
          _ => WhatsappMessageStatus.sent,
        };
        final createdAt =
            DateTime.tryParse(row['created_at'] as String? ?? '')?.toLocal();
        final timeLabel = createdAt == null
            ? 'Recent'
            : '${createdAt.day.toString().padLeft(2, '0')}/${createdAt.month.toString().padLeft(2, '0')} ${createdAt.hour.toString().padLeft(2, '0')}:${createdAt.minute.toString().padLeft(2, '0')}';

        return WhatsappMessageLog(
          id: row['id'] as String,
          ruleName: 'WhatsApp Automation',
          maskedCustomerNumber:
              (row['customer_phone_masked'] as String?) ?? '••••',
          messageType: (row['message_type'] as String?) == 'template'
              ? 'Template Message'
              : 'Service Reply (24h)',
          templateUsed: row['template_name'] as String?,
          timestampLabel: timeLabel,
          status: status,
          failureReason: row['error_message'] as String?,
        );
      }).toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<WhatsappAutomationRule> saveRule(WhatsappAutomationRule rule) async {
    final userId = _userId;
    if (userId == null) return rule;
    final businessId = await _findBusinessId(userId);
    if (businessId == null) return rule;

    final conditions = <String, dynamic>{
      'match_mode': rule.triggerType == WhatsappTriggerType.keywordMatch
          ? 'keyword'
          : 'any',
      if (rule.triggerType == WhatsappTriggerType.keywordMatch)
        'keywords': rule.keyword
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
      if (rule.templateName != null && rule.templateName!.isNotEmpty)
        'template_name': rule.templateName,
    };
    final scheduleSettings = <String, dynamic>{
      'working_hours_only':
          rule.triggerType == WhatsappTriggerType.businessHours,
    };
    final responseType =
        (rule.templateName != null && rule.templateName!.isNotEmpty)
            ? 'whatsapp_template'
            : 'text_reply';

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
              'trigger_type': 'incoming_whatsapp_message',
              'conditions': conditions,
              'response_type': responseType,
              'response_content': rule.replyText.trim(),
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
          'automation_type': 'WhatsApp',
          'description': rule.description.trim(),
          'is_enabled': rule.isActive,
        })
        .select('id')
        .single();

    final newId = insertedAuto['id'] as String;
    await _supabase.from('automation_rules').insert({
      'automation_id': newId,
      'trigger_type': 'incoming_whatsapp_message',
      'conditions': conditions,
      'response_type': responseType,
      'response_content': rule.replyText.trim(),
      'schedule_settings': scheduleSettings,
      'is_enabled': rule.isActive,
    });

    return WhatsappAutomationRule(
      id: newId,
      name: rule.name,
      description: rule.description,
      triggerType: rule.triggerType,
      replyText: rule.replyText,
      isActive: rule.isActive,
      keyword: rule.keyword,
      templateName: rule.templateName,
      repliesCount: rule.repliesCount,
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
}

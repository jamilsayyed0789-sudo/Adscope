import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../../core/services/supabase_service.dart';
import '../domain/automation_rule_models.dart';
import '../domain/unified_automation_models.dart';
import 'automation_service.dart';
import 'unified_automation_repository.dart';

/// Supabase-backed Automation & Rules repository enforcing authenticated
/// user ownership alongside PostgreSQL Row Level Security.
class SupabaseAutomationRepository
    implements AutomationService, UnifiedAutomationRepository {
  SupabaseAutomationRepository({this.client});

  final sb.SupabaseClient? client;

  sb.SupabaseClient get _supabase => client ?? SupabaseService.client;

  String _requireUserId() {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw const AutomationServiceException(
        'Please sign in to manage automations.',
      );
    }
    return user.id;
  }

  Future<String> _requireBusinessId(String userId) async {
    final row = await _supabase
        .from('businesses')
        .select('id')
        .eq('user_id', userId)
        .limit(1)
        .maybeSingle();
    if (row == null) {
      throw const AutomationServiceException(
        'No business profile found. Complete Business Settings first.',
      );
    }
    return row['id'] as String;
  }

  @override
  Future<List<UnifiedAutomationRule>> fetchAllRules() async {
    final records = await fetchAutomations();
    return records.map((r) => r.toUnified()).toList();
  }

  @override
  Future<List<AutomationRecord>> fetchAutomations() async {
    final userId = _requireUserId();
    try {
      final rows = await _supabase
          .from('automations')
          .select('*, automation_rules(*)')
          .eq('user_id', userId)
          .order('created_at', ascending: false);

      return rows
          .whereType<Map<String, dynamic>>()
          .map(AutomationRecord.fromJson)
          .toList();
    } on sb.PostgrestException catch (e) {
      throw AutomationServiceException(e.message);
    }
  }

  @override
  Future<AutomationRecord> createAutomation({
    required String automationName,
    required AutomationChannel channel,
    required String description,
    required bool isEnabled,
    required AutomationTriggerType triggerType,
    required Map<String, dynamic> conditions,
    required AutomationResponseType responseType,
    required String responseContent,
    Map<String, dynamic>? scheduleSettings,
  }) async {
    final validation = RuleValidator.validate(
      automationName: automationName,
      channel: channel,
      triggerType: triggerType,
      conditions: conditions,
      responseContent: responseContent,
    );
    if (!validation.isValid) {
      throw AutomationServiceException(validation.firstError!);
    }

    final userId = _requireUserId();
    try {
      final businessId = await _requireBusinessId(userId);
      final insertedAuto = await _supabase
          .from('automations')
          .insert({
            'user_id': userId,
            'business_id': businessId,
            'automation_name': automationName.trim(),
            'automation_type': channel.dbValue,
            'description': description.trim(),
            'is_enabled': isEnabled,
          })
          .select()
          .single();

      final automationId = insertedAuto['id'] as String;
      final insertedRule = await _supabase
          .from('automation_rules')
          .insert({
            'automation_id': automationId,
            'trigger_type': triggerType.dbValue,
            'conditions': conditions,
            'response_type': responseType.dbValue,
            'response_content': responseContent.trim(),
            'schedule_settings': scheduleSettings,
            'is_enabled': isEnabled,
          })
          .select()
          .single();

      return AutomationRecord.fromJson({
        ...insertedAuto,
        'automation_rules': [insertedRule],
      });
    } on sb.PostgrestException catch (e) {
      throw AutomationServiceException(e.message);
    }
  }

  @override
  Future<AutomationRecord> updateAutomation({
    required String automationId,
    required String automationName,
    required AutomationChannel channel,
    required String description,
    required bool isEnabled,
    required AutomationTriggerType triggerType,
    required Map<String, dynamic> conditions,
    required AutomationResponseType responseType,
    required String responseContent,
    Map<String, dynamic>? scheduleSettings,
  }) async {
    final validation = RuleValidator.validate(
      automationName: automationName,
      channel: channel,
      triggerType: triggerType,
      conditions: conditions,
      responseContent: responseContent,
    );
    if (!validation.isValid) {
      throw AutomationServiceException(validation.firstError!);
    }

    final userId = _requireUserId();
    final now = DateTime.now().toUtc().toIso8601String();
    try {
      final updatedAuto = await _supabase
          .from('automations')
          .update({
            'automation_name': automationName.trim(),
            'automation_type': channel.dbValue,
            'description': description.trim(),
            'is_enabled': isEnabled,
            'updated_at': now,
          })
          .eq('id', automationId)
          .eq('user_id', userId)
          .select()
          .single();

      final existingRules = await _supabase
          .from('automation_rules')
          .select('id')
          .eq('automation_id', automationId)
          .limit(1);

      if (existingRules.isNotEmpty) {
        await _supabase
            .from('automation_rules')
            .update({
              'trigger_type': triggerType.dbValue,
              'conditions': conditions,
              'response_type': responseType.dbValue,
              'response_content': responseContent.trim(),
              'schedule_settings': scheduleSettings,
              'is_enabled': isEnabled,
              'updated_at': now,
            })
            .eq('id', existingRules.first['id'] as String);
      } else {
        await _supabase.from('automation_rules').insert({
          'automation_id': automationId,
          'trigger_type': triggerType.dbValue,
          'conditions': conditions,
          'response_type': responseType.dbValue,
          'response_content': responseContent.trim(),
          'schedule_settings': scheduleSettings,
          'is_enabled': isEnabled,
        });
      }

      final allRules = await _supabase
          .from('automation_rules')
          .select()
          .eq('automation_id', automationId);

      return AutomationRecord.fromJson({
        ...updatedAuto,
        'automation_rules': allRules,
      });
    } on sb.PostgrestException catch (e) {
      throw AutomationServiceException(e.message);
    }
  }

  @override
  Future<void> toggleAutomation(String automationId, bool enabled) async {
    final userId = _requireUserId();
    try {
      await _supabase
          .from('automations')
          .update({
            'is_enabled': enabled,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', automationId)
          .eq('user_id', userId);
    } on sb.PostgrestException catch (e) {
      throw AutomationServiceException(e.message);
    }
  }

  @override
  Future<void> deleteAutomation(String automationId) async {
    final userId = _requireUserId();
    try {
      await _supabase
          .from('automations')
          .delete()
          .eq('id', automationId)
          .eq('user_id', userId);
    } on sb.PostgrestException catch (e) {
      throw AutomationServiceException(e.message);
    }
  }

  @override
  Future<AutomationRuleRecord> addRule({
    required String automationId,
    required AutomationChannel channel,
    required AutomationTriggerType triggerType,
    required Map<String, dynamic> conditions,
    required AutomationResponseType responseType,
    required String responseContent,
    Map<String, dynamic>? scheduleSettings,
    bool isEnabled = true,
  }) async {
    _requireUserId();
    final validation = RuleValidator.validate(
      automationName: 'Rule',
      channel: channel,
      triggerType: triggerType,
      conditions: conditions,
      responseContent: responseContent,
    );
    if (!validation.isValid) {
      throw AutomationServiceException(validation.firstError!);
    }
    try {
      final inserted = await _supabase
          .from('automation_rules')
          .insert({
            'automation_id': automationId,
            'trigger_type': triggerType.dbValue,
            'conditions': conditions,
            'response_type': responseType.dbValue,
            'response_content': responseContent.trim(),
            'schedule_settings': scheduleSettings,
            'is_enabled': isEnabled,
          })
          .select()
          .single();
      return AutomationRuleRecord.fromJson(inserted);
    } on sb.PostgrestException catch (e) {
      throw AutomationServiceException(e.message);
    }
  }
}

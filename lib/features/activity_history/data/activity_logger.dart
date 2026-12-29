import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../../core/services/supabase_service.dart';
import '../../automations/domain/unified_automation_models.dart';
import '../domain/activity_models.dart';

/// Common logging interface shared across SMS, WhatsApp, and Call modules.
/// Never logs OTPs, credentials, or raw unmasked customer phone numbers.
abstract interface class ActivityLogger {
  Future<void> logEvent({
    required UnifiedChannel channel,
    required String eventType,
    required String eventDescription,
    required ActivityExecutionStatus status,
    String? automationId,
    String? ruleName,
    String? maskedPhoneNumber,
    String? responseAction,
    String? externalReferenceId,
    String? errorCode,
    String? safeErrorDescription,
  });
}

/// Safe in-memory [ActivityLogger] for unit/widget tests.
class InMemoryActivityLogger implements ActivityLogger {
  final List<ActivityRecord> entries = [];

  @override
  Future<void> logEvent({
    required UnifiedChannel channel,
    required String eventType,
    required String eventDescription,
    required ActivityExecutionStatus status,
    String? automationId,
    String? ruleName,
    String? maskedPhoneNumber,
    String? responseAction,
    String? externalReferenceId,
    String? errorCode,
    String? safeErrorDescription,
  }) async {
    final now = DateTime.now();
    entries.insert(
      0,
      ActivityRecord(
        eventId: 'ACT-${now.millisecondsSinceEpoch}',
        channel: channel,
        eventType: eventType,
        maskedCustomerNumber: maskedPhoneNumber ?? '••••',
        triggerDescription: eventDescription,
        automatedResponse: responseAction ?? eventDescription,
        ruleName: ruleName ?? channel.name.toUpperCase(),
        timestamp: now,
        timestampLabel: 'Just now',
        status: status,
        failureReason: safeErrorDescription,
        externalReferenceId: externalReferenceId,
        errorCode: errorCode,
        automationId: automationId,
      ),
    );
  }
}

/// Supabase-backed common logger writing to `public.activity_logs`.
class SupabaseActivityLogger implements ActivityLogger {
  SupabaseActivityLogger({this.client});

  final sb.SupabaseClient? client;

  sb.SupabaseClient get _supabase => client ?? SupabaseService.client;

  @override
  Future<void> logEvent({
    required UnifiedChannel channel,
    required String eventType,
    required String eventDescription,
    required ActivityExecutionStatus status,
    String? automationId,
    String? ruleName,
    String? maskedPhoneNumber,
    String? responseAction,
    String? externalReferenceId,
    String? errorCode,
    String? safeErrorDescription,
  }) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;

    final dbChannel = switch (channel) {
      UnifiedChannel.sms => 'SMS',
      UnifiedChannel.whatsapp => 'WhatsApp',
      UnifiedChannel.call => 'Call',
    };
    final dbStatus = switch (status) {
      ActivityExecutionStatus.successful => 'success',
      ActivityExecutionStatus.failed => 'failed',
      ActivityExecutionStatus.pending => 'pending',
      ActivityExecutionStatus.skipped => 'skipped',
    };

    try {
      await _supabase.from('activity_logs').insert({
        'user_id': userId,
        'automation_id': automationId,
        'channel': dbChannel,
        'event_type': eventType,
        'event_description': eventDescription,
        'execution_status': dbStatus,
        'external_reference_id': externalReferenceId,
        'error_code': errorCode,
        'metadata': {
          'rule_name': ?ruleName,
          'masked_phone': ?maskedPhoneNumber,
          'response_action': ?responseAction,
          'error_description': ?safeErrorDescription,
        },
      });
    } catch (_) {
      // Logging must never crash primary user workflows.
    }
  }
}

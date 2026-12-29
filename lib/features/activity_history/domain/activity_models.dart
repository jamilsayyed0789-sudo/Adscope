import '../../automations/domain/unified_automation_models.dart';

/// Execution status of a logged automation activity.
enum ActivityExecutionStatus { successful, failed, pending, skipped }

/// Date range filter options for Activity History.
enum ActivityDateRange { allTime, today, last7Days }

/// Sort order for Activity History timeline.
enum ActivitySortOrder { newestFirst, oldestFirst }

/// Unified activity log entry across SMS, WhatsApp, and Call channels.
class ActivityRecord {
  const ActivityRecord({
    required this.eventId,
    required this.channel,
    required this.eventType,
    required this.maskedCustomerNumber,
    required this.triggerDescription,
    required this.automatedResponse,
    required this.ruleName,
    required this.timestamp,
    required this.timestampLabel,
    required this.status,
    this.failureReason,
    this.externalReferenceId,
    this.errorCode,
    this.automationId,
  });

  final String eventId;
  final UnifiedChannel channel;
  final String eventType;
  final String maskedCustomerNumber;
  final String triggerDescription;
  final String automatedResponse;
  final String ruleName;
  final DateTime timestamp;
  final String timestampLabel;
  final ActivityExecutionStatus status;
  final String? failureReason;
  final String? externalReferenceId;
  final String? errorCode;
  final String? automationId;

  String get channelLabel => switch (channel) {
        UnifiedChannel.sms => 'SMS',
        UnifiedChannel.whatsapp => 'WhatsApp',
        UnifiedChannel.call => 'Calls',
      };

  String get statusLabel => switch (status) {
        ActivityExecutionStatus.successful => 'Successful',
        ActivityExecutionStatus.failed => 'Failed',
        ActivityExecutionStatus.pending => 'Pending',
        ActivityExecutionStatus.skipped => 'Skipped',
      };
}

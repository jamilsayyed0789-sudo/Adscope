import '../../automations/domain/unified_automation_models.dart';
import '../domain/activity_models.dart';

/// Paginated response for Activity History queries.
class ActivityPage {
  const ActivityPage({
    required this.items,
    required this.hasMore,
  });

  final List<ActivityRecord> items;
  final bool hasMore;
}

/// Contract for fetching cross-channel activity logs with pagination.
abstract interface class ActivityRepository {
  Future<List<ActivityRecord>> fetchActivityLogs();

  Future<ActivityPage> fetchActivityPage({
    int page = 0,
    int pageSize = 20,
    UnifiedChannel? channel,
    ActivityExecutionStatus? status,
    ActivityDateRange dateRange = ActivityDateRange.allTime,
    String searchQuery = '',
    ActivitySortOrder sortOrder = ActivitySortOrder.newestFirst,
  });
}

/// Structured sample activity logs matching Stitch 7.1–7.2.
class SampleActivityRepository implements ActivityRepository {
  @override
  Future<List<ActivityRecord>> fetchActivityLogs() async {
    return [
      ActivityRecord(
        eventId: 'EVT-9041',
        channel: UnifiedChannel.sms,
        eventType: 'SMS Auto-reply Sent',
        maskedCustomerNumber: '+91 98XXXXXX45',
        triggerDescription: 'Incoming SMS matched "Customer Welcome"',
        automatedResponse:
            'Thanks for messaging Sharma Electronics! Our store is open 10 AM – 8:30 PM.',
        ruleName: 'Customer Welcome',
        timestamp: DateTime(2026, 12, 18, 10, 30),
        timestampLabel: 'Today, 10:30 AM',
        status: ActivityExecutionStatus.successful,
      ),
      ActivityRecord(
        eventId: 'EVT-9040',
        channel: UnifiedChannel.whatsapp,
        eventType: 'WhatsApp Reply Sent',
        maskedCustomerNumber: '+91 97XXXXXX12',
        triggerDescription: 'Incoming WhatsApp message within 24h window',
        automatedResponse:
            'Namaste! Welcome to Sharma Electronics. Reply with PRICE or SUPPORT.',
        ruleName: 'WhatsApp Welcome Message',
        timestamp: DateTime(2026, 12, 18, 10, 15),
        timestampLabel: 'Today, 10:15 AM',
        status: ActivityExecutionStatus.successful,
      ),
      ActivityRecord(
        eventId: 'EVT-9039',
        channel: UnifiedChannel.call,
        eventType: 'Missed Call Detected',
        maskedCustomerNumber: '+91 99XXXXXX78',
        triggerDescription: 'Missed incoming call after 10s delay',
        automatedResponse:
            'Sorry we missed your call at Sharma Electronics! We will call back shortly.',
        ruleName: 'Missed Call Follow-up',
        timestamp: DateTime(2026, 12, 18, 9, 50),
        timestampLabel: 'Today, 9:50 AM',
        status: ActivityExecutionStatus.successful,
      ),
      ActivityRecord(
        eventId: 'EVT-9038',
        channel: UnifiedChannel.sms,
        eventType: 'SMS Failed',
        maskedCustomerNumber: '+91 96XXXXXX08',
        triggerDescription: 'Keyword match: PRICE',
        automatedResponse: 'Catalog link SMS not delivered',
        ruleName: 'Price Inquiry Auto-Reply',
        timestamp: DateTime(2026, 12, 17, 19, 15),
        timestampLabel: 'Yesterday, 7:15 PM',
        status: ActivityExecutionStatus.failed,
        failureReason: 'Carrier delivery timeout (Error 302).',
        errorCode: 'SMS_302',
      ),
      ActivityRecord(
        eventId: 'EVT-9037',
        channel: UnifiedChannel.whatsapp,
        eventType: 'WhatsApp Failed',
        maskedCustomerNumber: '+91 95XXXXXX33',
        triggerDescription: 'Outbound template follow-up',
        automatedResponse: 'flash_sale_alert template blocked',
        ruleName: 'Promo Template Broadcast',
        timestamp: DateTime(2026, 12, 14, 15, 20),
        timestampLabel: 'Dec 14, 3:20 PM',
        status: ActivityExecutionStatus.failed,
        failureReason: 'Template rejected by Meta or 24h window expired.',
        errorCode: 'META_131047',
      ),
    ];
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
    final all = await fetchActivityLogs();
    final start = page * pageSize;
    if (start >= all.length) {
      return const ActivityPage(items: [], hasMore: false);
    }
    final end = (start + pageSize).clamp(0, all.length);
    return ActivityPage(
      items: all.sublist(start, end),
      hasMore: end < all.length,
    );
  }
}

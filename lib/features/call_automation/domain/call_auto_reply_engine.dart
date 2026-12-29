import '../../sms_automation/data/sms_sender.dart';
import '../data/method_channel_android_call_service.dart';
import 'call_models.dart';

/// Processing outcome for a detected Android call event.
enum CallProcessingOutcome {
  replied,
  skippedDisabled,
  skippedRestrictedNumber,
  skippedDuplicateEvent,
  skippedCooldown,
  skippedNoMatchingRule,
  skippedWhatsappNotEligible,
  failedDelivery,
}

/// Result of evaluating a call event through [CallAutoReplyEngine].
class CallProcessingResult {
  const CallProcessingResult({
    required this.outcome,
    this.matchedRule,
    this.logEntry,
    this.reason,
  });

  final CallProcessingOutcome outcome;
  final CallAutomationRule? matchedRule;
  final CallEventLog? logEntry;
  final String? reason;
}

/// Evaluates incoming/missed/rejected/outgoing call events against active rules
/// with emergency/premium number filtering, deduplication, and cooldowns.
class CallAutoReplyEngine {
  CallAutoReplyEngine({
    required this.smsSender,
    this.cooldown = const Duration(minutes: 30),
  });

  final SmsSender smsSender;
  final Duration cooldown;
  final Set<String> _processedEventIds = {};
  final Map<String, DateTime> _lastReplyByCaller = {};

  static const Set<String> _emergencyNumbers = {
    '100',
    '101',
    '102',
    '108',
    '112',
    '911',
    '999',
  };

  static bool isRestrictedOrEmergencyNumber(String rawNumber) {
    final digits = rawNumber.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return true;
    if (_emergencyNumbers.contains(digits)) return true;
    if (digits.length < 7) return true; // Short codes / emergency / service codes
    if (digits.startsWith('1800') || digits.startsWith('1900')) return true;
    return false;
  }

  static String maskPhoneNumber(String raw) {
    final cleaned = raw.trim();
    if (cleaned.length <= 4) return 'Unknown';
    final prefix = cleaned.substring(0, cleaned.length >= 6 ? 6 : 2);
    final suffix = cleaned.substring(cleaned.length - 2);
    return '$prefix •••$suffix';
  }

  Future<CallProcessingResult> processCallEvent({
    required IncomingCallEvent event,
    required List<CallAutomationRule> rules,
    required bool callAutomationEnabled,
    required bool smsSendingAuthorized,
    bool whatsappTemplateEligible = false,
  }) async {
    if (!callAutomationEnabled) {
      return const CallProcessingResult(
        outcome: CallProcessingOutcome.skippedDisabled,
        reason: 'Call automation is disabled.',
      );
    }

    if (event.eventId.isNotEmpty &&
        !_processedEventIds.add(event.eventId)) {
      return const CallProcessingResult(
        outcome: CallProcessingOutcome.skippedDuplicateEvent,
        reason: 'Duplicate call event ignored.',
      );
    }

    if (event.isExcludedContact ||
        isRestrictedOrEmergencyNumber(event.phoneNumber)) {
      return const CallProcessingResult(
        outcome: CallProcessingOutcome.skippedRestrictedNumber,
        reason: 'Emergency, short-code, or excluded contact skipped.',
      );
    }

    final normalized = event.phoneNumber.replaceAll(RegExp(r'[^0-9+]'), '');
    final lastReply = _lastReplyByCaller[normalized];
    if (lastReply != null && event.occurredAt.difference(lastReply) < cooldown) {
      return const CallProcessingResult(
        outcome: CallProcessingOutcome.skippedCooldown,
        reason: 'Cooldown active for this caller.',
      );
    }

    final matched = _findMatchingRule(rules, event.eventType);
    if (matched == null) {
      return const CallProcessingResult(
        outcome: CallProcessingOutcome.skippedNoMatchingRule,
        reason: 'No active call rule matched this event.',
      );
    }

    if (matched.responseChannel == CallResponseChannel.whatsappTemplate) {
      if (!whatsappTemplateEligible) {
        final log = CallEventLog(
          id: 'clog-${event.occurredAt.millisecondsSinceEpoch}',
          maskedNumber: maskPhoneNumber(event.phoneNumber),
          eventType: event.eventType,
          dateTimeLabel: 'Just now',
          responseAction: 'WhatsApp Template',
          status: CallHistoryStatus.skipped,
          failureReason:
              'WhatsApp requires Meta Business connection, customer opt-in, and approved template.',
        );
        return CallProcessingResult(
          outcome: CallProcessingOutcome.skippedWhatsappNotEligible,
          matchedRule: matched,
          logEntry: log,
          reason: log.failureReason,
        );
      }
    }

    final sendResult = await smsSender.sendReply(
      recipient: event.phoneNumber,
      message: matched.responseMessage,
      explicitlyAuthorized: smsSendingAuthorized,
    );

    if (sendResult.success) {
      _lastReplyByCaller[normalized] = event.occurredAt;
    }

    final log = CallEventLog(
      id: 'clog-${event.occurredAt.millisecondsSinceEpoch}',
      maskedNumber: maskPhoneNumber(event.phoneNumber),
      eventType: event.eventType,
      dateTimeLabel: 'Just now',
      responseAction: matched.channelLabel,
      status: sendResult.success
          ? CallHistoryStatus.successful
          : CallHistoryStatus.failed,
      failureReason: sendResult.errorMessage,
    );

    return CallProcessingResult(
      outcome: sendResult.success
          ? CallProcessingOutcome.replied
          : CallProcessingOutcome.failedDelivery,
      matchedRule: matched,
      logEntry: log,
      reason: sendResult.errorMessage,
    );
  }

  CallAutomationRule? _findMatchingRule(
    List<CallAutomationRule> rules,
    CallEventType eventType,
  ) {
    for (final rule in rules) {
      if (!rule.isActive) continue;
      if (rule.eventType == eventType) return rule;
    }
    return null;
  }
}

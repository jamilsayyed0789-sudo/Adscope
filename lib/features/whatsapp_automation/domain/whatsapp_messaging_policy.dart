import 'whatsapp_models.dart';

/// Enforces official Meta WhatsApp Business Platform messaging restrictions.
abstract final class WhatsappMessagingPolicy {
  static const Duration serviceWindowDuration = Duration(hours: 24);

  /// Free-form service replies are only permitted inside Meta's 24-hour
  /// customer-initiated messaging window.
  static bool isWithin24HourWindow(
    DateTime? lastCustomerMessageAt, {
    DateTime? now,
  }) {
    if (lastCustomerMessageAt == null) return false;
    final current = now ?? DateTime.now();
    final diff = current.difference(lastCustomerMessageAt);
    return !diff.isNegative && diff <= serviceWindowDuration;
  }

  /// Validates whether an outgoing WhatsApp automation reply is eligible.
  static ({bool allowed, String? reason}) canSendReply({
    required DateTime? lastCustomerMessageAt,
    required bool hasCustomerOptIn,
    WhatsappTemplate? template,
    DateTime? now,
  }) {
    if (isWithin24HourWindow(lastCustomerMessageAt, now: now)) {
      return (allowed: true, reason: null);
    }
    if (!hasCustomerOptIn) {
      return (
        allowed: false,
        reason:
            'Customer opt-in is required to message outside the 24-hour service window.',
      );
    }
    if (template == null || template.status != WhatsappTemplateStatus.approved) {
      return (
        allowed: false,
        reason:
            'Outside the 24-hour window, only Meta-approved templates may be sent.',
      );
    }
    return (allowed: true, reason: null);
  }

  /// Matches incoming WhatsApp webhook message text against enabled rules.
  static WhatsappAutomationRule? matchRule(
    List<WhatsappAutomationRule> rules,
    String incomingText,
  ) {
    final normalized = incomingText.trim().toLowerCase();
    for (final rule in rules) {
      if (!rule.isActive) continue;
      switch (rule.triggerType) {
        case WhatsappTriggerType.incomingMessage:
          return rule;
        case WhatsappTriggerType.keywordMatch:
          final kw = rule.keyword.trim().toLowerCase();
          if (kw.isNotEmpty && normalized.contains(kw)) {
            return rule;
          }
        case WhatsappTriggerType.businessHours:
          continue;
      }
    }
    return null;
  }
}

/// Prevents duplicate Meta webhook event processing by `meta_message_id`.
class WhatsappWebhookDeduplicator {
  final Set<String> _seenIds = {};

  bool markIfNew(String metaMessageId) {
    if (metaMessageId.trim().isEmpty) return false;
    return _seenIds.add(metaMessageId.trim());
  }
}

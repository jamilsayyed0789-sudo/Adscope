import '../data/android_sms_service.dart';
import '../data/sms_sender.dart';
import 'sms_models.dart';

/// Processing outcome for an incoming SMS event.
enum SmsProcessingOutcome {
  replied,
  skippedDisabled,
  skippedInvalidRecipient,
  skippedOtpOrAutomated,
  skippedDuplicateEvent,
  skippedCooldown,
  skippedWorkingHours,
  skippedDailyLimit,
  skippedMonthlyLimit,
  skippedNoMatchingRule,
  failedDelivery,
}

/// Detailed result of running [SmsAutoReplyEngine.processIncomingSms].
class SmsProcessingResult {
  const SmsProcessingResult({
    required this.outcome,
    this.matchedRule,
    this.logEntry,
    this.reason,
  });

  final SmsProcessingOutcome outcome;
  final SmsAutomationRule? matchedRule;
  final SmsActivityLog? logEntry;
  final String? reason;
}

/// Evaluates incoming SMS events against active rules with OTP filtering,
/// duplicate-event deduplication, and per-sender reply-loop cooldowns.
class SmsAutoReplyEngine {
  SmsAutoReplyEngine({
    required this.sender,
    this.cooldown = const Duration(minutes: 30),
  });

  final SmsSender sender;
  final Duration cooldown;
  final Set<String> _processedEventIds = {};
  final Map<String, DateTime> _lastReplyBySender = {};

  static final RegExp _otpKeywordRegex = RegExp(
    r'\b(otp|one[- ]time[- ]password|verification code|verify code|passcode|auth code|do not share|cvv|pin is)\b',
    caseSensitive: false,
  );

  /// Alphanumeric carrier/transactional sender IDs (e.g. VM-HDFCBK, AD-AMAZON)
  /// should never receive automated replies.
  static bool isAutomatedOrOtpMessage(String sender, String body) {
    final trimmedSender = sender.trim();
    if (trimmedSender.isEmpty) return true;
    final hasLetters = RegExp(r'[A-Za-z]').hasMatch(trimmedSender);
    if (hasLetters) return true;
    if (_otpKeywordRegex.hasMatch(body)) return true;
    return false;
  }

  static bool isValidRecipientNumber(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty || RegExp(r'[A-Za-z]').hasMatch(trimmed)) return false;
    final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    return digits.length >= 7 && digits.length <= 15;
  }

  static String maskPhoneNumber(String raw) {
    final cleaned = raw.trim();
    if (cleaned.length <= 4) return '••••';
    final prefix = cleaned.substring(0, cleaned.length >= 6 ? 6 : 2);
    final suffix = cleaned.substring(cleaned.length - 2);
    return '$prefix •••$suffix';
  }

  Future<SmsProcessingResult> processIncomingSms({
    required IncomingSmsEvent event,
    required List<SmsAutomationRule> rules,
    required bool smsAutomationEnabled,
    required bool explicitlyAuthorized,
    String? ownPhoneNumber,
    SmsAutoReplySettings? settings,
    int dailyCount = 0,
    int monthlyCount = 0,
  }) async {
    final effectiveEnabled =
        smsAutomationEnabled && (settings?.autoReplyEnabled ?? true);
    if (!effectiveEnabled) {
      return const SmsProcessingResult(
        outcome: SmsProcessingOutcome.skippedDisabled,
        reason: 'SMS automation is disabled.',
      );
    }

    if (event.eventId.isNotEmpty &&
        !_processedEventIds.add(event.eventId)) {
      return const SmsProcessingResult(
        outcome: SmsProcessingOutcome.skippedDuplicateEvent,
        reason: 'Duplicate SMS event ignored.',
      );
    }

    final normalizedSender = _normalizePhone(event.sender);
    if (ownPhoneNumber != null &&
        ownPhoneNumber.isNotEmpty &&
        normalizedSender == _normalizePhone(ownPhoneNumber)) {
      return const SmsProcessingResult(
        outcome: SmsProcessingOutcome.skippedOtpOrAutomated,
        reason: 'Self-number ignored to prevent reply loop.',
      );
    }

    if (isAutomatedOrOtpMessage(event.sender, event.body)) {
      return const SmsProcessingResult(
        outcome: SmsProcessingOutcome.skippedOtpOrAutomated,
        reason: 'OTP, verification, or alphanumeric sender ignored.',
      );
    }

    if (!isValidRecipientNumber(event.sender)) {
      return const SmsProcessingResult(
        outcome: SmsProcessingOutcome.skippedInvalidRecipient,
        reason: 'Invalid or non-numeric sender number.',
      );
    }

    final lastReply = _lastReplyBySender[normalizedSender];
    if (lastReply != null &&
        event.receivedAt.difference(lastReply) < cooldown) {
      return const SmsProcessingResult(
        outcome: SmsProcessingOutcome.skippedCooldown,
        reason: 'Cooldown active for this sender.',
      );
    }

    if (settings != null) {
      if (settings.activeDays.isNotEmpty &&
          !settings.activeDays.contains(event.receivedAt.weekday)) {
        return const SmsProcessingResult(
          outcome: SmsProcessingOutcome.skippedWorkingHours,
          reason: 'Outside configured days of operation.',
        );
      }
      if (!_isWithinHours(
        event.receivedAt,
        settings.workingHoursStart,
        settings.workingHoursEnd,
      )) {
        return const SmsProcessingResult(
          outcome: SmsProcessingOutcome.skippedWorkingHours,
          reason: 'Outside configured working hours.',
        );
      }
      if (dailyCount >= settings.dailyLimit) {
        return const SmsProcessingResult(
          outcome: SmsProcessingOutcome.skippedDailyLimit,
          reason: 'Adsscope daily auto-reply limit reached.',
        );
      }
      if (monthlyCount >= settings.monthlyLimit) {
        return const SmsProcessingResult(
          outcome: SmsProcessingOutcome.skippedMonthlyLimit,
          reason: 'Adsscope monthly auto-reply limit reached.',
        );
      }
    }

    final matched = _findMatchingRule(rules, event.body, event.receivedAt);
    final replyText = matched?.replyMessage ??
        (settings != null && settings.defaultReply.trim().isNotEmpty
            ? settings.defaultReply.trim()
            : null);
    if (replyText == null) {
      return const SmsProcessingResult(
        outcome: SmsProcessingOutcome.skippedNoMatchingRule,
        reason: 'No active SMS rule matched.',
      );
    }

    final sendResult = await sender.sendReply(
      recipient: event.sender,
      message: replyText,
      explicitlyAuthorized: explicitlyAuthorized,
      subscriptionId: settings?.selectedSimSubscriptionId,
    );

    if (sendResult.success) {
      _lastReplyBySender[normalizedSender] = event.receivedAt;
    }

    final log = SmsActivityLog(
      id: 'sms-log-${event.receivedAt.millisecondsSinceEpoch}',
      ruleName: matched?.name ?? 'Default Auto-Reply',
      maskedCustomerNumber: maskPhoneNumber(event.sender),
      receivedMessage: 'Incoming SMS trigger',
      automatedReply: sendResult.success
          ? replyText
          : (sendResult.errorMessage ?? replyText),
      dateTimeLabel: 'Just now',
      status: sendResult.status,
      selectedSimLabel: settings?.selectedSimLabel,
      failureReason: sendResult.errorMessage,
    );

    return SmsProcessingResult(
      outcome: sendResult.success
          ? SmsProcessingOutcome.replied
          : SmsProcessingOutcome.failedDelivery,
      matchedRule: matched,
      logEntry: log,
      reason: sendResult.errorMessage,
    );
  }

  SmsAutomationRule? _findMatchingRule(
    List<SmsAutomationRule> rules,
    String body,
    DateTime at,
  ) {
    for (final rule in rules) {
      if (!rule.isActive) continue;
      switch (rule.triggerType) {
        case SmsTriggerType.incomingSms:
          return rule;
        case SmsTriggerType.keywordMatch:
          final kw = rule.keyword.trim();
          if (kw.isEmpty) continue;
          final hay = rule.caseSensitive ? body : body.toLowerCase();
          final needle = rule.caseSensitive ? kw : kw.toLowerCase();
          final matches = rule.matchCondition == SmsMatchCondition.exactMatch
              ? hay.trim() == needle
              : hay.contains(needle);
          if (matches) return rule;
        case SmsTriggerType.businessHours:
          if (_isWithinHours(at, rule.startTime, rule.endTime)) {
            return rule;
          }
      }
    }
    return null;
  }

  bool _isWithinHours(DateTime at, String start, String end) {
    final s = _parseMinutes(start);
    final e = _parseMinutes(end);
    if (s == null || e == null) return true;
    final nowMins = at.hour * 60 + at.minute;
    return nowMins >= s && nowMins <= e;
  }

  int? _parseMinutes(String hhmm) {
    final parts = hhmm.split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    return h * 60 + m;
  }

  String _normalizePhone(String raw) => raw.replaceAll(RegExp(r'[^0-9+]'), '');
}

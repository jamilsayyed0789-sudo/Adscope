/// Client/shared mirror of backend usage-limit & authorization rules for
/// validation and deterministic testing. Authoritative enforcement runs on
/// the backend.
class UsageLimitGuard {
  final Set<String> _processedIdempotencyKeys = {};

  bool canConsumeSms({
    required int smsLimit,
    required int smsUsed,
    required int requestedQuantity,
    required DateTime cycleStart,
    required DateTime cycleEnd,
    required DateTime at,
  }) {
    if (at.isBefore(cycleStart) || !at.isBefore(cycleEnd)) return false;
    if (requestedQuantity <= 0) return false;
    return smsUsed + requestedQuantity <= smsLimit;
  }

  /// Returns the updated `smsUsed` count, or `null` if blocked/skipped.
  int? tryDeductSms({
    required String idempotencyKey,
    required int smsLimit,
    required int smsUsed,
    required int quantity,
    required DateTime cycleStart,
    required DateTime cycleEnd,
    required DateTime at,
    required bool isDeliveryFailed,
    bool providerConfirmedBillable = false,
  }) {
    if (!_processedIdempotencyKeys.add(idempotencyKey)) {
      return null; // Duplicate usage deduction prevented
    }
    if (isDeliveryFailed && !providerConfirmedBillable) {
      return smsUsed; // Do not charge for failed messages
    }
    if (!canConsumeSms(
      smsLimit: smsLimit,
      smsUsed: smsUsed,
      requestedQuantity: quantity,
      cycleStart: cycleStart,
      cycleEnd: cycleEnd,
      at: at,
    )) {
      return null;
    }
    return smsUsed + quantity;
  }
}

/// Validates admin-only plan management authorization.
abstract final class AdminPlanAuthorization {
  static bool canManagePlans(String userRole) => userRole == 'admin';
}

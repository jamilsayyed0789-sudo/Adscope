export interface UsageCycleWindow {
  userId: string;
  subscriptionId: string;
  smsLimit: number;
  smsUsed: number;
  cycleStart: Date;
  cycleEnd: Date;
}

export interface UsageDeductionRequest {
  userId: string;
  subscriptionId: string;
  channel: 'SMS' | 'WhatsApp' | 'Call';
  usageType: string;
  quantity: number;
  idempotencyKey: string;
  occurredAt: Date;
  isDeliveryFailed: boolean;
  providerConfirmedBillable?: boolean;
}

/**
 * Enforces per-customer SMS credits, billing-cycle boundaries, and duplicate
 * usage deduction prevention on the backend.
 */
export class UsageLimitEnforcer {
  private readonly processedKeys = new Set<string>();

  canConsumeSms(window: UsageCycleWindow, requestedQty: number, at: Date): {
    allowed: boolean;
    remaining: number;
    reason?: string;
  } {
    if (at < window.cycleStart || at >= window.cycleEnd) {
      return {
        allowed: false,
        remaining: 0,
        reason: 'Current billing cycle has expired or not started.',
      };
    }
    const remaining = Math.max(0, window.smsLimit - window.smsUsed);
    if (requestedQty <= 0) {
      return { allowed: false, remaining, reason: 'Quantity must be positive.' };
    }
    if (window.smsUsed + requestedQty > window.smsLimit) {
      return {
        allowed: false,
        remaining,
        reason: 'Monthly SMS credit limit exceeded.',
      };
    }
    return { allowed: true, remaining };
  }

  recordUsage(
    window: UsageCycleWindow,
    req: UsageDeductionRequest,
  ): { recorded: boolean; skippedReason?: string } {
    if (this.processedKeys.has(req.idempotencyKey)) {
      return { recorded: false, skippedReason: 'Duplicate usage event ignored.' };
    }

    // Never charge customers for failed messages unless provider confirms billable.
    if (req.isDeliveryFailed && !req.providerConfirmedBillable) {
      this.processedKeys.add(req.idempotencyKey);
      return {
        recorded: false,
        skippedReason: 'Failed delivery not deducted from customer credits.',
      };
    }

    if (req.channel === 'SMS') {
      const check = this.canConsumeSms(window, req.quantity, req.occurredAt);
      if (!check.allowed) {
        return { recorded: false, skippedReason: check.reason };
      }
      window.smsUsed += req.quantity;
    }

    this.processedKeys.add(req.idempotencyKey);
    return { recorded: true };
  }
}

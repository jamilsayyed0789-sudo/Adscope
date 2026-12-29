export interface PlanRecord {
  id: string;
  planName: string;
  monthlyPriceInr: number;
  smsLimit: number;
  featureLimits: Record<string, unknown>;
  isActive: boolean;
}

export function assertAdminRole(role: string): void {
  if (role !== 'admin') {
    throw new Error('403 Forbidden: Admin privileges required.');
  }
}

/**
 * Admin-only subscription plan management service.
 * Ordinary customers are strictly blocked by assertAdminRole & Supabase RLS.
 */
export class AdminPlanService {
  private readonly plans = new Map<string, PlanRecord>();

  createPlan(actorRole: string, plan: PlanRecord): PlanRecord {
    assertAdminRole(actorRole);
    this.plans.set(plan.id, plan);
    return plan;
  }

  updatePlan(
    actorRole: string,
    planId: string,
    updates: Partial<Pick<PlanRecord, 'monthlyPriceInr' | 'smsLimit' | 'isActive'>>,
  ): PlanRecord {
    assertAdminRole(actorRole);
    const existing = this.plans.get(planId);
    if (!existing) {
      throw new Error('Plan not found.');
    }
    const next: PlanRecord = { ...existing, ...updates };
    this.plans.set(planId, next);
    return next;
  }
}

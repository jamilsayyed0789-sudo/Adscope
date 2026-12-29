export interface AccountDeletionStore {
  markRequestProcessing(requestId: string, userId: string): Promise<void>;
  purgeUserData(userId: string): Promise<void>;
  deleteAuthUser(userId: string): Promise<void>;
  markRequestCompleted(requestId: string): Promise<void>;
}

/**
 * Trusted backend account deletion service.
 * Executes with service-role privileges on the server—never in Flutter.
 */
export class AccountDeletionService {
  constructor(private readonly store: AccountDeletionStore) {}

  async processDeletionRequest(params: {
    requestId: string;
    userId: string;
  }): Promise<{ completed: boolean }> {
    await this.store.markRequestProcessing(params.requestId, params.userId);
    await this.store.purgeUserData(params.userId);
    await this.store.deleteAuthUser(params.userId);
    await this.store.markRequestCompleted(params.requestId);
    return { completed: true };
  }
}

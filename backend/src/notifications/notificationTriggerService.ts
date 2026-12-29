export type NotificationEventType =
  | 'automation_success'
  | 'automation_failed'
  | 'sms_quota_80'
  | 'sms_quota_100'
  | 'whatsapp_attention'
  | 'subscription_activated'
  | 'subscription_expiring'
  | 'payment_success'
  | 'payment_failed'
  | 'security_alert';

export interface NotificationSettingsRow {
  sms_alerts: boolean;
  whatsapp_alerts: boolean;
  call_alerts: boolean;
  failed_alerts: boolean;
  usage_notifications: boolean;
  low_sms_warnings: boolean;
  subscription_notifications: boolean;
  security_alerts: true; // Always enforced true for account protection
}

export interface NotificationPayload {
  userId: string;
  title: string;
  message: string;
  notificationType: NotificationEventType;
  relatedRecordId?: string;
  metadata?: Record<string, unknown>;
}

export interface NotificationStore {
  insertNotification(payload: NotificationPayload): Promise<{ id: string }>;
  getSettings(userId: string): Promise<NotificationSettingsRow | null>;
  getActiveDeviceTokens(userId: string): Promise<string[]>;
}

export interface FcmDispatcher {
  sendMulticast(params: {
    tokens: string[];
    title: string;
    body: string;
    data: Record<string, string>;
  }): Promise<{ successCount: number; failureCount: number }>;
}

/**
 * Trusted backend notification trigger service.
 * Critical billing, usage, automation, WhatsApp, and security notifications
 * are generated here on the server—never directly from the Flutter client.
 */
export class NotificationTriggerService {
  constructor(
    private readonly store: NotificationStore,
    private readonly fcm: FcmDispatcher,
  ) {}

  async emit(payload: NotificationPayload): Promise<{ stored: boolean; pushSent: boolean }> {
    const settings = await this.store.getSettings(payload.userId);
    if (!this.isCategoryEnabled(payload.notificationType, settings)) {
      return { stored: false, pushSent: false };
    }

    const { id } = await this.store.insertNotification(payload);
    const tokens = await this.store.getActiveDeviceTokens(payload.userId);
    if (tokens.length === 0) {
      return { stored: true, pushSent: false };
    }

    await this.fcm.sendMulticast({
      tokens,
      title: payload.title,
      body: payload.message,
      data: {
        notification_id: id,
        notification_type: payload.notificationType,
        ...(payload.relatedRecordId ? { related_record_id: payload.relatedRecordId } : {}),
      },
    });

    return { stored: true, pushSent: true };
  }

  private isCategoryEnabled(
    type: NotificationEventType,
    settings: NotificationSettingsRow | null,
  ): boolean {
    if (type === 'security_alert') {
      // Security-critical alerts cannot be silently disabled.
      return true;
    }
    if (!settings) return true;

    switch (type) {
      case 'automation_success':
        return settings.sms_alerts || settings.whatsapp_alerts || settings.call_alerts;
      case 'automation_failed':
        return settings.failed_alerts;
      case 'sms_quota_80':
      case 'sms_quota_100':
        return settings.usage_notifications && settings.low_sms_warnings;
      case 'whatsapp_attention':
        return settings.whatsapp_alerts;
      case 'subscription_activated':
      case 'subscription_expiring':
      case 'payment_success':
      case 'payment_failed':
        return settings.subscription_notifications;
    }
  }
}

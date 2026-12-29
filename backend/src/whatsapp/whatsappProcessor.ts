export type WhatsappMessageStatus = 'sent' | 'delivered' | 'read' | 'failed';

export interface WhatsappRuleConfig {
  id: string;
  userId: string;
  isEnabled: boolean;
  triggerType: 'incoming_whatsapp_message' | 'keyword' | 'business_hours';
  keywords?: string[];
  replyText: string;
  approvedTemplateName?: string;
  templateStatus?: 'approved' | 'pending' | 'rejected';
}

export interface MetaCloudApiClient {
  sendTextMessage(params: {
    phoneNumberId: string;
    accessToken: string;
    to: string;
    body: string;
  }): Promise<{ messageId: string }>;

  sendTemplateMessage(params: {
    phoneNumberId: string;
    accessToken: string;
    to: string;
    templateName: string;
    languageCode: string;
  }): Promise<{ messageId: string }>;
}

/**
 * Official Meta Graph API v21.0 client (never uses WhatsApp Web / scraping).
 */
export class OfficialMetaCloudApiClient implements MetaCloudApiClient {
  constructor(private readonly apiVersion = 'v21.0') {}

  async sendTextMessage(params: {
    phoneNumberId: string;
    accessToken: string;
    to: string;
    body: string;
  }): Promise<{ messageId: string }> {
    const res = await fetch(
      `https://graph.facebook.com/${this.apiVersion}/${params.phoneNumberId}/messages`,
      {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${params.accessToken}`,
          'Content-Type': 'application/json',
        },
        signal: AbortSignal.timeout(10000),
        body: JSON.stringify({
          messaging_product: 'whatsapp',
          recipient_type: 'individual',
          to: params.to,
          type: 'text',
          text: { preview_url: false, body: params.body },
        }),
      },
    );
    const json = (await res.json()) as {
      messages?: Array<{ id: string }>;
      error?: { message: string };
    };
    if (!res.ok || !json.messages?.[0]?.id) {
      throw new Error(json.error?.message ?? 'Meta Cloud API text send failed.');
    }
    return { messageId: json.messages[0].id };
  }

  async sendTemplateMessage(params: {
    phoneNumberId: string;
    accessToken: string;
    to: string;
    templateName: string;
    languageCode: string;
  }): Promise<{ messageId: string }> {
    const res = await fetch(
      `https://graph.facebook.com/${this.apiVersion}/${params.phoneNumberId}/messages`,
      {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${params.accessToken}`,
          'Content-Type': 'application/json',
        },
        signal: AbortSignal.timeout(10000),
        body: JSON.stringify({
          messaging_product: 'whatsapp',
          to: params.to,
          type: 'template',
          template: {
            name: params.templateName,
            language: { code: params.languageCode },
          },
        }),
      },
    );
    const json = (await res.json()) as {
      messages?: Array<{ id: string }>;
      error?: { message: string };
    };
    if (!res.ok || !json.messages?.[0]?.id) {
      throw new Error(json.error?.message ?? 'Meta Cloud API template send failed.');
    }
    return { messageId: json.messages[0].id };
  }
}

export function isWithin24HourServiceWindow(
  lastCustomerMessageAt: Date | null,
  now: Date = new Date(),
): boolean {
  if (!lastCustomerMessageAt) return false;
  const diffMs = now.getTime() - lastCustomerMessageAt.getTime();
  return diffMs >= 0 && diffMs <= 24 * 60 * 60 * 1000;
}

export class WhatsappWebhookProcessor {
  private readonly processedInboundIds = new Set<string>();

  constructor(private readonly cloudApi: MetaCloudApiClient) {}

  isDuplicateInbound(metaMessageId: string): boolean {
    if (this.processedInboundIds.has(metaMessageId)) return true;
    this.processedInboundIds.add(metaMessageId);
    return false;
  }

  matchRule(rules: WhatsappRuleConfig[], textBody: string): WhatsappRuleConfig | null {
    const normalized = textBody.trim().toLowerCase();
    for (const rule of rules) {
      if (!rule.isEnabled) continue;
      if (rule.triggerType === 'incoming_whatsapp_message') return rule;
      if (rule.triggerType === 'keyword' && rule.keywords?.length) {
        const hit = rule.keywords.some((k) =>
          normalized.includes(k.trim().toLowerCase()),
        );
        if (hit) return rule;
      }
    }
    return null;
  }

  async sendEligibleReply(params: {
    phoneNumberId: string;
    accessToken: string;
    to: string;
    rule: WhatsappRuleConfig;
    lastCustomerMessageAt: Date | null;
    hasCustomerOptIn: boolean;
  }): Promise<{ sent: boolean; messageId?: string; reason?: string }> {
    const inWindow = isWithin24HourServiceWindow(params.lastCustomerMessageAt);
    if (inWindow) {
      const res = await this.cloudApi.sendTextMessage({
        phoneNumberId: params.phoneNumberId,
        accessToken: params.accessToken,
        to: params.to,
        body: params.rule.replyText,
      });
      return { sent: true, messageId: res.messageId };
    }

    if (
      !params.hasCustomerOptIn ||
      !params.rule.approvedTemplateName ||
      params.rule.templateStatus !== 'approved'
    ) {
      return {
        sent: false,
        reason:
          'Outside 24-hour customer service window; requires customer opt-in and a Meta-approved template.',
      };
    }

    const res = await this.cloudApi.sendTemplateMessage({
      phoneNumberId: params.phoneNumberId,
      accessToken: params.accessToken,
      to: params.to,
      templateName: params.rule.approvedTemplateName,
      languageCode: 'en',
    });
    return { sent: true, messageId: res.messageId };
  }
}

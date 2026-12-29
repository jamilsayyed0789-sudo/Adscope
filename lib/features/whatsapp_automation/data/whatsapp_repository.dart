import '../domain/whatsapp_models.dart';

/// Contract for WhatsApp automation rules, templates, logs, and usage.
abstract interface class WhatsappRepository {
  Future<WhatsappUsageSummary> fetchUsageSummary();
  Future<List<WhatsappAutomationRule>> fetchRules();
  Future<List<WhatsappTemplate>> fetchTemplates();
  Future<List<WhatsappMessageLog>> fetchMessageHistory();
  Future<WhatsappAutomationRule> saveRule(WhatsappAutomationRule rule);
  Future<void> toggleRule(String id, bool isActive);
  Future<void> deleteRule(String id);
}

/// Structured dummy repository matching Stitch 4.1–4.9.
class SampleWhatsappRepository implements WhatsappRepository {
  @override
  Future<WhatsappUsageSummary> fetchUsageSummary() async {
    return const WhatsappUsageSummary(
      totalMessages: 1280,
      successfulReplies: 1268,
      failedMessages: 12,
      serviceMessages: 640,
      utilityMessages: 410,
      marketingMessages: 218,
      estimatedChargesLabel: '₹ 1,420.50',
    );
  }

  @override
  Future<List<WhatsappAutomationRule>> fetchRules() async {
    return const [
      WhatsappAutomationRule(
        id: 'wa-1',
        name: 'Welcome Message',
        description: 'Greet new customer inquiries within 24h service window',
        triggerType: WhatsappTriggerType.incomingMessage,
        replyText:
            'Namaste! Welcome to Sharma Electronics. Reply with PRICE or SUPPORT for quick help.',
        isActive: true,
        repliesCount: 540,
      ),
      WhatsappAutomationRule(
        id: 'wa-2',
        name: 'Product Enquiry',
        description: 'Share catalog template when customer asks for PRICE',
        triggerType: WhatsappTriggerType.keywordMatch,
        keyword: 'PRICE',
        templateName: 'order_confirmation_v2',
        replyText:
            'Hi! Check our latest offers and stock availability at https://sharmaelectronics.in.',
        isActive: true,
        repliesCount: 412,
      ),
      WhatsappAutomationRule(
        id: 'wa-3',
        name: 'Business Closed Reply',
        description: 'Auto-reply outside store hours (8:30 PM – 10:00 AM)',
        triggerType: WhatsappTriggerType.businessHours,
        replyText:
            'We are currently closed. Our store hours are 10:00 AM – 8:30 PM.',
        isActive: false,
        repliesCount: 185,
      ),
    ];
  }

  @override
  Future<List<WhatsappTemplate>> fetchTemplates() async {
    return const [
      WhatsappTemplate(
        id: 'tpl-1',
        name: 'order_confirmation_v2',
        category: WhatsappTemplateCategory.utility,
        language: 'English (en)',
        body:
            'Hi {{1}}, your order #{{2}} at Sharma Electronics is confirmed. Expected delivery: {{3}}.',
        status: WhatsappTemplateStatus.approved,
      ),
      WhatsappTemplate(
        id: 'tpl-2',
        name: 'diwali_offer_promo',
        category: WhatsappTemplateCategory.marketing,
        language: 'English (en)',
        body:
            'Festive Sale at Sharma Electronics! Get up to 20% off on LED TVs & appliances this week.',
        status: WhatsappTemplateStatus.pending,
      ),
      WhatsappTemplate(
        id: 'tpl-3',
        name: 'service_visit_update',
        category: WhatsappTemplateCategory.utility,
        language: 'Hindi (hi)',
        body:
            'Namaste {{1}}, hamare technician {{2}} baje aapke address par visit karenge.',
        status: WhatsappTemplateStatus.approved,
      ),
      WhatsappTemplate(
        id: 'tpl-4',
        name: 'flash_sale_alert',
        category: WhatsappTemplateCategory.marketing,
        language: 'English (en)',
        body: 'Hurry! Limited time flash sale ends tonight. Shop now!',
        status: WhatsappTemplateStatus.rejected,
        rejectionReason:
            'Missing opt-out instructions required for Marketing templates.',
      ),
    ];
  }

  @override
  Future<List<WhatsappMessageLog>> fetchMessageHistory() async {
    return const [
      WhatsappMessageLog(
        id: 'wlog-1',
        ruleName: 'Welcome Message',
        maskedCustomerNumber: '+91 98112 •••19',
        messageType: 'Service Window Reply',
        timestampLabel: 'Today, 10:40 AM',
        status: WhatsappMessageStatus.read,
      ),
      WhatsappMessageLog(
        id: 'wlog-2',
        ruleName: 'Product Enquiry',
        maskedCustomerNumber: '+91 99201 •••10',
        messageType: 'Template Message',
        templateUsed: 'order_confirmation_v2',
        timestampLabel: 'Today, 10:22 AM',
        status: WhatsappMessageStatus.delivered,
      ),
      WhatsappMessageLog(
        id: 'wlog-3',
        ruleName: 'Festive Promo',
        maskedCustomerNumber: '+91 97654 •••08',
        messageType: 'Marketing Template',
        templateUsed: 'flash_sale_alert',
        timestampLabel: 'Yesterday, 7:15 PM',
        status: WhatsappMessageStatus.failed,
        failureReason: 'Template not approved by Meta / 24h window closed.',
      ),
    ];
  }

  @override
  Future<WhatsappAutomationRule> saveRule(WhatsappAutomationRule rule) async =>
      rule;

  @override
  Future<void> toggleRule(String id, bool isActive) async {}

  @override
  Future<void> deleteRule(String id) async {}
}

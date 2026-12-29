/// Connection state for the official Meta WhatsApp Business Platform.
enum WhatsappConnectionStatus { notConnected, connectedDemo, expired }

/// Supported WhatsApp automation triggers.
enum WhatsappTriggerType { incomingMessage, keywordMatch, businessHours }

/// Official Meta template categories.
enum WhatsappTemplateCategory { utility, marketing, authentication }

/// Meta template approval statuses (confirmed only by backend/Meta API).
enum WhatsappTemplateStatus { approved, pending, rejected }

/// Delivery/execution status for WhatsApp message logs.
enum WhatsappMessageStatus { read, delivered, sent, failed }

/// Connected WhatsApp Business Platform account summary.
class WhatsappAccountInfo {
  const WhatsappAccountInfo({
    required this.businessName,
    required this.maskedPhoneNumber,
    required this.phoneNumberId,
    required this.wabaId,
    required this.status,
  });

  final String businessName;
  final String maskedPhoneNumber;
  final String phoneNumberId;
  final String wabaId;
  final WhatsappConnectionStatus status;

  WhatsappAccountInfo copyWith({
    WhatsappConnectionStatus? status,
  }) {
    return WhatsappAccountInfo(
      businessName: businessName,
      maskedPhoneNumber: maskedPhoneNumber,
      phoneNumberId: phoneNumberId,
      wabaId: wabaId,
      status: status ?? this.status,
    );
  }
}

/// Single WhatsApp automation rule.
class WhatsappAutomationRule {
  const WhatsappAutomationRule({
    required this.id,
    required this.name,
    required this.description,
    required this.triggerType,
    required this.replyText,
    required this.isActive,
    this.keyword = '',
    this.templateName,
    this.repliesCount = 0,
  });

  final String id;
  final String name;
  final String description;
  final WhatsappTriggerType triggerType;
  final String replyText;
  final bool isActive;
  final String keyword;
  final String? templateName;
  final int repliesCount;

  String get triggerLabel => switch (triggerType) {
        WhatsappTriggerType.incomingMessage => 'Incoming Message',
        WhatsappTriggerType.keywordMatch => 'Keyword Match',
        WhatsappTriggerType.businessHours => 'Business Hours',
      };

  WhatsappAutomationRule copyWith({
    String? name,
    String? description,
    WhatsappTriggerType? triggerType,
    String? replyText,
    bool? isActive,
    String? keyword,
    String? templateName,
    int? repliesCount,
  }) {
    return WhatsappAutomationRule(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      triggerType: triggerType ?? this.triggerType,
      replyText: replyText ?? this.replyText,
      isActive: isActive ?? this.isActive,
      keyword: keyword ?? this.keyword,
      templateName: templateName ?? this.templateName,
      repliesCount: repliesCount ?? this.repliesCount,
    );
  }
}

/// Meta WhatsApp Business message template.
class WhatsappTemplate {
  const WhatsappTemplate({
    required this.id,
    required this.name,
    required this.category,
    required this.language,
    required this.body,
    required this.status,
    this.rejectionReason,
  });

  final String id;
  final String name;
  final WhatsappTemplateCategory category;
  final String language;
  final String body;
  final WhatsappTemplateStatus status;
  final String? rejectionReason;

  String get categoryLabel => switch (category) {
        WhatsappTemplateCategory.utility => 'Utility',
        WhatsappTemplateCategory.marketing => 'Marketing',
        WhatsappTemplateCategory.authentication => 'Authentication',
      };
}

/// Single WhatsApp message execution log.
class WhatsappMessageLog {
  const WhatsappMessageLog({
    required this.id,
    required this.ruleName,
    required this.maskedCustomerNumber,
    required this.messageType,
    required this.timestampLabel,
    required this.status,
    this.templateUsed,
    this.failureReason,
  });

  final String id;
  final String ruleName;
  final String maskedCustomerNumber;
  final String messageType;
  final String timestampLabel;
  final WhatsappMessageStatus status;
  final String? templateUsed;
  final String? failureReason;
}

/// Monthly WhatsApp usage & estimated Meta billing breakdown (sample data).
class WhatsappUsageSummary {
  const WhatsappUsageSummary({
    required this.totalMessages,
    required this.successfulReplies,
    required this.failedMessages,
    required this.serviceMessages,
    required this.utilityMessages,
    required this.marketingMessages,
    required this.estimatedChargesLabel,
  });

  final int totalMessages;
  final int successfulReplies;
  final int failedMessages;
  final int serviceMessages;
  final int utilityMessages;
  final int marketingMessages;
  final String estimatedChargesLabel;
}

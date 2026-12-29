import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:adsscope/features/whatsapp_automation/data/whatsapp_repository.dart';
import 'package:adsscope/features/whatsapp_automation/domain/whatsapp_messaging_policy.dart';
import 'package:adsscope/features/whatsapp_automation/domain/whatsapp_models.dart';
import 'package:adsscope/features/whatsapp_automation/presentation/whatsapp_connection_screen.dart';
import 'package:adsscope/features/whatsapp_automation/presentation/whatsapp_controller.dart';
import 'package:adsscope/theme/app_theme.dart';

void main() {
  group('WhatsappMessagingPolicy & Deduplicator', () {
    test('enforces 24-hour customer service window and approved template rules',
        () {
      final now = DateTime(2026, 12, 19, 14, 0);
      final inside24h = now.subtract(const Duration(hours: 12));
      final outside24h = now.subtract(const Duration(hours: 25));

      const approvedTpl = WhatsappTemplate(
        id: 't1',
        name: 'order_confirmation_v2',
        category: WhatsappTemplateCategory.utility,
        language: 'en',
        body: 'Order confirmed',
        status: WhatsappTemplateStatus.approved,
      );
      const pendingTpl = WhatsappTemplate(
        id: 't2',
        name: 'promo_draft',
        category: WhatsappTemplateCategory.marketing,
        language: 'en',
        body: 'Promo',
        status: WhatsappTemplateStatus.pending,
      );

      // Inside 24h: free-form reply allowed
      expect(
        WhatsappMessagingPolicy.canSendReply(
          lastCustomerMessageAt: inside24h,
          hasCustomerOptIn: false,
          now: now,
        ).allowed,
        isTrue,
      );

      // Outside 24h without opt-in: blocked
      expect(
        WhatsappMessagingPolicy.canSendReply(
          lastCustomerMessageAt: outside24h,
          hasCustomerOptIn: false,
          template: approvedTpl,
          now: now,
        ).allowed,
        isFalse,
      );

      // Outside 24h with pending template: blocked
      expect(
        WhatsappMessagingPolicy.canSendReply(
          lastCustomerMessageAt: outside24h,
          hasCustomerOptIn: true,
          template: pendingTpl,
          now: now,
        ).allowed,
        isFalse,
      );

      // Outside 24h with opt-in + approved template: allowed
      expect(
        WhatsappMessagingPolicy.canSendReply(
          lastCustomerMessageAt: outside24h,
          hasCustomerOptIn: true,
          template: approvedTpl,
          now: now,
        ).allowed,
        isTrue,
      );
    });

    test('deduplicates Meta webhook message IDs and matches active rules',
        () async {
      final dedup = WhatsappWebhookDeduplicator();
      expect(dedup.markIfNew('wamid.HBgMOTE5'), isTrue);
      expect(dedup.markIfNew('wamid.HBgMOTE5'), isFalse);

      final rules = await SampleWhatsappRepository().fetchRules();
      final matched = WhatsappMessagingPolicy.matchRule(rules, 'Hi there');
      expect(matched?.name, 'Welcome Message');
    });
  });

  testWidgets('WhatsappConnectionScreen asks confirmation before disconnect',
      (WidgetTester tester) async {
    final controller = WhatsappController();
    await tester.runAsync(() async {
      await controller.load();
      await controller.connectDemo();
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: WhatsappConnectionScreen(controller: controller),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Disconnect'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Disconnect'));
    await tester.pumpAndSettle();

    expect(find.text('Disconnect WhatsApp Business'), findsOneWidget);
  });
}

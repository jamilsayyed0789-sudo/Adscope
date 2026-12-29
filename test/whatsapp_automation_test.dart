import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:adsscope/features/whatsapp_automation/domain/whatsapp_models.dart';
import 'package:adsscope/features/whatsapp_automation/presentation/whatsapp_connection_screen.dart';
import 'package:adsscope/features/whatsapp_automation/presentation/whatsapp_controller.dart';
import 'package:adsscope/features/whatsapp_automation/presentation/whatsapp_dashboard_screen.dart';
import 'package:adsscope/features/whatsapp_automation/presentation/whatsapp_templates_screen.dart';
import 'package:adsscope/theme/app_theme.dart';

void main() {
  group('WhatsappController', () {
    test('loads sample data, manages demo connection, rules, and pending templates',
        () async {
      final controller = WhatsappController();
      await controller.load();

      expect(controller.account.status, WhatsappConnectionStatus.notConnected);
      expect(controller.rules.length, 3);
      expect(controller.activeRulesCount, 2);
      expect(controller.templates.length, 4);

      await controller.connectDemo();
      expect(
        controller.account.status,
        WhatsappConnectionStatus.connectedDemo,
      );

      await controller.disconnect();
      expect(controller.account.status, WhatsappConnectionStatus.notConnected);

      controller.submitTemplateDraft(
        name: 'Order Shipped',
        category: WhatsappTemplateCategory.utility,
        body: 'Your order has shipped!',
      );
      expect(controller.templates.first.name, 'order_shipped');
      expect(
        controller.templates.first.status,
        WhatsappTemplateStatus.pending,
      );
    });
  });

  group('WhatsApp Screens', () {
    testWidgets('WhatsappDashboardScreen renders connection status and metrics',
        (WidgetTester tester) async {
      final controller = WhatsappController();
      await controller.load();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: WhatsappDashboardScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('WhatsApp Automation'), findsOneWidget);
      expect(find.text('Connection: Not Connected'), findsOneWidget);
      expect(find.text('+91 98765 •••10'), findsOneWidget);
      expect(find.text('Manage Account'), findsOneWidget);
      expect(find.text('1280'), findsOneWidget);
    });

    testWidgets('WhatsappConnectionScreen connects and disconnects demo state',
        (WidgetTester tester) async {
      final controller = WhatsappController();
      await controller.load();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: WhatsappConnectionScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Not Connected'), findsOneWidget);
      await tester.ensureVisible(find.text('Connect WhatsApp Business'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Connect WhatsApp Business'));
      await tester.pumpAndSettle();

      expect(find.text('Connected (Demo)'), findsOneWidget);
      expect(find.text('Disconnect'), findsOneWidget);
    });

    testWidgets('WhatsappTemplatesScreen displays Approved, Pending, Rejected',
        (WidgetTester tester) async {
      final controller = WhatsappController();
      await controller.load();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: WhatsappTemplatesScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('order_confirmation_v2'), findsOneWidget);
      expect(find.text('Approved'), findsAtLeastNWidgets(1));
      expect(find.text('Pending'), findsAtLeastNWidgets(1));
    });
  });
}

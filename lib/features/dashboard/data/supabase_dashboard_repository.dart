import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../../../core/services/supabase_service.dart';
import '../../../core/utils/network_timeout.dart';
import '../domain/dashboard_models.dart';
import 'dashboard_repository.dart';

/// Fetches live dashboard metrics in 3 parallel batched queries (no N+1 loops).
/// Falls back to zero-state [LiveDashboardRepository] when signed out.
class SupabaseDashboardRepository implements DashboardRepository {
  SupabaseDashboardRepository({sb.SupabaseClient? client})
      : _overrideClient = client;

  final sb.SupabaseClient? _overrideClient;
  sb.SupabaseClient get _supabase => _overrideClient ?? SupabaseService.client;

  @override
  Future<DashboardData?> fetchDashboard({
    required String userName,
    required String businessName,
    bool simulateEmpty = false,
    bool simulateError = false,
  }) async {
    if (simulateEmpty) return null;
    if (simulateError) {
      throw Exception('Unable to load dashboard data.');
    }

    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) {
      return const LiveDashboardRepository().fetchDashboard(
        userName: userName,
        businessName: businessName,
      );
    }

    final results = await withNetworkTimeout(
      Future.wait<dynamic>([
        _safeSelect(() => _supabase
            .from('automations')
            .select('automation_type, is_enabled')
            .eq('user_id', userId)),
        _safeSelect(() => _supabase
            .from('activity_logs')
            .select(
              'id, channel, event_type, event_description, execution_status, created_at',
            )
            .eq('user_id', userId)
            .order('created_at', ascending: false)
            .limit(50)),
        _safeSingle(() => _supabase
            .from('user_subscriptions')
            .select(
              'subscription_status, renewal_date, subscription_plans(plan_name, sms_limit)',
            )
            .eq('user_id', userId)
            .order('created_at', ascending: false)
            .limit(1)
            .maybeSingle()),
      ]),
      message: 'Dashboard loading timed out. Pull to refresh.',
    );

    final autoRows = results[0] as List<dynamic>;
    final activityRows = results[1] as List<dynamic>;
    final subRow = results[2] as Map<String, dynamic>?;

    var smsRules = 0;
    var waRules = 0;
    var callRules = 0;
    for (final raw in autoRows) {
      final row = raw as Map<String, dynamic>;
      if (row['is_enabled'] != true) continue;
      final type = (row['automation_type'] as String? ?? '').toUpperCase();
      if (type == 'SMS') {
        smsRules++;
      } else if (type == 'WHATSAPP') {
        waRules++;
      } else if (type == 'CALL') {
        callRules++;
      }
    }

    var smsUsed = 0;
    var waUsed = 0;
    var successCount = 0;
    var failedCount = 0;
    final recent = <RecentActivityItem>[];

    for (final raw in activityRows) {
      final row = raw as Map<String, dynamic>;
      final channelStr = (row['channel'] as String? ?? '').toLowerCase();
      final statusStr =
          (row['execution_status'] as String? ?? '').toLowerCase();

      if (statusStr == 'success' || statusStr == 'successful') {
        successCount++;
        if (channelStr == 'sms') smsUsed++;
        if (channelStr == 'whatsapp') waUsed++;
      } else if (statusStr == 'failed') {
        failedCount++;
      }

      if (recent.length < 5) {
        final channel = switch (channelStr) {
          'whatsapp' => AutomationChannelType.whatsapp,
          'call' => AutomationChannelType.call,
          _ => AutomationChannelType.sms,
        };
        recent.add(
          RecentActivityItem(
            id: row['id'] as String? ?? '',
            channel: channel,
            eventType: row['event_type'] as String? ?? 'Automation Event',
            maskedCustomerNumber: '—',
            automationAction:
                row['event_description'] as String? ?? channelStr.toUpperCase(),
            dateTimeLabel: _formatTime(row['created_at'] as String?),
            statusLabel: statusStr.isEmpty
                ? 'Pending'
                : '${statusStr[0].toUpperCase()}${statusStr.substring(1)}',
            isSuccess: statusStr == 'success' || statusStr == 'successful',
          ),
        );
      }
    }

    final planMap = subRow?['subscription_plans'] as Map<String, dynamic>?;
    final planName = (planMap?['plan_name'] as String?) ?? 'Free / Local';
    final smsQuota = (planMap?['sms_limit'] as int?) ?? 500;
    final smsRemaining = (smsQuota - smsUsed).clamp(0, smsQuota);

    return DashboardData(
      userName: userName,
      businessName: businessName,
      overview: DashboardOverviewStats(
        activeAutomations: smsRules + waRules + callRules,
        messagesSent: smsUsed + waUsed,
        successfulReplies: successCount,
        failedAutomations: failedCount,
        remainingSmsQuota: smsRemaining,
        whatsappSent: waUsed,
      ),
      channels: [
        ChannelSummary(
          channel: AutomationChannelType.sms,
          title: 'SMS Automation',
          description: 'Auto-replies to incoming SMS',
          statusLabel: smsRules > 0 ? 'Active' : 'Inactive',
          isActive: smsRules > 0,
          activeRulesCount: smsRules,
          actionLabel: 'Open SMS',
        ),
        ChannelSummary(
          channel: AutomationChannelType.whatsapp,
          title: 'WhatsApp Automation',
          description: 'WhatsApp Business Platform',
          statusLabel: waRules > 0 ? 'Active' : 'Not Connected',
          isActive: waRules > 0,
          activeRulesCount: waRules,
          actionLabel: 'Open WhatsApp',
        ),
        ChannelSummary(
          channel: AutomationChannelType.call,
          title: 'Call Event Automation',
          description: 'Missed & rejected call replies',
          statusLabel: callRules > 0 ? 'Active' : 'Inactive',
          isActive: callRules > 0,
          activeRulesCount: callRules,
          actionLabel: 'Open Calls',
        ),
      ],
      usage: MonthlyUsageSummary(
        smsQuota: smsQuota,
        smsUsed: smsUsed,
        smsRemaining: smsRemaining,
        whatsappQuota: 0,
        whatsappUsed: waUsed,
        planName: planName,
        renewalDateLabel: _formatTime(subRow?['renewal_date'] as String?),
        monthlyBars: const [],
      ),
      recentActivities: recent,
    );
  }

  Future<List<dynamic>> _safeSelect(Future<List<dynamic>> Function() fn) async {
    try {
      return await fn();
    } catch (_) {
      return const [];
    }
  }

  Future<Map<String, dynamic>?> _safeSingle(
    Future<Map<String, dynamic>?> Function() fn,
  ) async {
    try {
      return await fn();
    } catch (_) {
      return null;
    }
  }

  String _formatTime(String? iso) {
    if (iso == null || iso.isEmpty) return '—';
    final dt = DateTime.tryParse(iso)?.toLocal();
    if (dt == null) return '—';
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')} '
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}

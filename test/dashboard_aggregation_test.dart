import 'package:adsscope/features/dashboard/data/dashboard_repository.dart';
import 'package:adsscope/features/dashboard/presentation/dashboard_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('LiveDashboardRepository returns clean zero-state without dummy data',
      () async {
    final controller = DashboardController(
      repository: const LiveDashboardRepository(),
      userName: 'Test User',
      businessName: 'Test Biz',
    );

    await controller.loadDashboard();

    expect(controller.state, DashboardViewState.loaded);
    expect(controller.data?.overview.activeAutomations, 0);
    expect(controller.data?.overview.messagesSent, 0);
    expect(controller.data?.recentActivities, isEmpty);
  });
}

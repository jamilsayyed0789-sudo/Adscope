import 'package:adsscope/features/call_automation/data/call_repository.dart';
import 'package:adsscope/features/call_automation/presentation/call_controller.dart';
import 'package:adsscope/features/sms_automation/data/sms_repository.dart';
import 'package:adsscope/features/sms_automation/presentation/sms_controller.dart';
import 'package:flutter_test/flutter_test.dart';

class _FailingSmsRepo extends SampleSmsRepository {
  @override
  Future<void> toggleRule(String id, bool isActive) async {
    throw Exception('Server refused toggle');
  }
}

class _FailingCallRepo extends SampleCallRepository {
  @override
  Future<void> toggleRule(String id, bool isActive) async {
    throw Exception('Server refused toggle');
  }
}

void main() {
  test('SmsController rolls back toggleRule when repository fails', () async {
    final controller = SmsController(repository: _FailingSmsRepo());
    await controller.load();

    final original = controller.rules.first;
    final ok = await controller.toggleRule(original.id, !original.isActive);

    expect(ok, isFalse);
    expect(controller.rules.first.isActive, original.isActive);
    expect(controller.errorMessage, isNotNull);
  });

  test('CallController rolls back toggleRule when repository fails', () async {
    final controller = CallController(repository: _FailingCallRepo());
    await controller.load();

    final original = controller.rules.first;
    final ok = await controller.toggleRule(original.id, !original.isActive);

    expect(ok, isFalse);
    expect(controller.rules.first.isActive, original.isActive);
    expect(controller.errorMessage, isNotNull);
  });
}

import 'package:adsscope/core/utils/debouncer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Debouncer waits 300ms after last call and cancels earlier calls', () async {
    final debouncer = Debouncer(duration: const Duration(milliseconds: 300));
    final calls = <String>[];

    debouncer.run(() => calls.add('a'));
    await Future<void>.delayed(const Duration(milliseconds: 100));
    debouncer.run(() => calls.add('ab'));
    await Future<void>.delayed(const Duration(milliseconds: 100));
    debouncer.run(() => calls.add('abc'));

    expect(calls, isEmpty);
    await Future<void>.delayed(const Duration(milliseconds: 350));
    expect(calls, ['abc']);

    debouncer.dispose();
  });
}

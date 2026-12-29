import 'dart:async';

import 'package:adsscope/core/utils/network_timeout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('withNetworkTimeout', () {
    test('returns result when operation completes before timeout', () async {
      final result = await withNetworkTimeout(
        Future<String>.value('ok'),
        timeout: const Duration(milliseconds: 200),
      );
      expect(result, 'ok');
    });

    test('throws TimeoutException with user-facing message on expiry', () async {
      final completer = Completer<String>();
      await expectLater(
        () => withNetworkTimeout(
          completer.future,
          timeout: const Duration(milliseconds: 10),
          message: 'Sign-in timed out. Check your connection and try again.',
        ),
        throwsA(
          isA<TimeoutException>().having(
            (e) => e.message,
            'message',
            'Sign-in timed out. Check your connection and try again.',
          ),
        ),
      );
    });
  });
}

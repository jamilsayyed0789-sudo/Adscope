import 'dart:async';

import 'package:flutter/foundation.dart';

/// Delays execution until [duration] has elapsed since the last call,
/// cancelling any pending older callback.
class Debouncer {
  Debouncer({this.duration = const Duration(milliseconds: 300)});

  final Duration duration;
  Timer? _timer;

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(duration, action);
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
  }

  void dispose() => cancel();
}

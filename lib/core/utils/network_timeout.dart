import 'dart:async';

/// Runs an asynchronous network or database operation with a bounded timeout
/// and throws a [TimeoutException] containing a user-facing message.
Future<T> withNetworkTimeout<T>(
  Future<T> future, {
  Duration timeout = const Duration(seconds: 15),
  String message = 'Request timed out. Check your connection and try again.',
}) {
  return future.timeout(
    timeout,
    onTimeout: () => throw TimeoutException(message, timeout),
  );
}

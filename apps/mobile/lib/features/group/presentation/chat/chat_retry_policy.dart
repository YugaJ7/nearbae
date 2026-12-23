import 'dart:math' as math;

import 'package:meta/meta.dart';
import 'package:nearbae/core/errors/app_failure.dart';

/// Whether [failure] is a 429 (the chat `RATE_LIMITED` limit or the global
/// `THROTTLED` limit).
bool isRateLimitedFailure(AppFailure failure) =>
    failure is ApiFailure &&
    (failure.statusCode == 429 ||
        failure.code == 'RATE_LIMITED' ||
        failure.code == 'THROTTLED');

/// Whether sending again cannot help: a 4xx other than 408 and 429, or an
/// auth failure. Everything else (offline, server waking, 5xx, unknown) is
/// transient and retried.
bool isPermanentSendFailure(AppFailure failure) => switch (failure) {
  ApiFailure(:final statusCode) =>
    statusCode >= 400 &&
        statusCode < 500 &&
        statusCode != 408 &&
        !isRateLimitedFailure(failure),
  AuthFailure() => true,
  NetworkFailure() || ServerUnavailableFailure() || UnknownFailure() => false,
};

/// The server's `details.retryAfterS` hint on a 429, if any.
Duration? retryAfterHint(AppFailure failure) {
  if (failure is! ApiFailure) return null;
  final seconds = failure.details['retryAfterS'];
  if (seconds is! num || seconds <= 0) return null;
  return Duration(
    milliseconds: (seconds * Duration.millisecondsPerSecond).round(),
  );
}

/// When the chat retries a message after a transient failure, and when it
/// gives up and marks the message failed.
@immutable
final class ChatRetryPolicy {
  /// Creates a [ChatRetryPolicy]. Tests pass short delays.
  const new({
    this.delays = const [Duration(seconds: 2), Duration(seconds: 5)],
    this.maxAttempts = 3,
    this.rateLimitMinDelay = const Duration(seconds: 15),
    this.rateLimitMaxDelay = const Duration(minutes: 1),
  });

  /// Wait after the n-th failed attempt is `delays[n - 1]`; the last value
  /// repeats when there are more attempts than delays.
  final List<Duration> delays;

  /// Attempts, the first send included, before a message is marked failed.
  final int maxAttempts;

  /// Shortest wait after a 429.
  final Duration rateLimitMinDelay;

  /// Longest wait taken from the server's `retryAfterS` hint.
  final Duration rateLimitMaxDelay;

  /// Whether a message that failed [failedAttempts] times is given up on.
  bool isExhausted(int failedAttempts) => failedAttempts >= maxAttempts;

  /// How long to wait after the [failedAttempts]-th failure, [failure].
  Duration delayAfter(int failedAttempts, AppFailure failure) {
    final backoff = delays.isEmpty
        ? Duration.zero
        : delays[math.min(math.max(failedAttempts - 1, 0), delays.length - 1)];
    if (!isRateLimitedFailure(failure)) return backoff;
    final hint = retryAfterHint(failure);
    var wait = rateLimitMinDelay;
    if (hint != null && hint > wait) {
      wait = hint < rateLimitMaxDelay ? hint : rateLimitMaxDelay;
    }
    if (wait < rateLimitMinDelay) wait = rateLimitMinDelay;
    return backoff > wait ? backoff : wait;
  }
}

import 'dart:async';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:nearbae/core/network/server_status_listener.dart';

/// Adds `X-Request-Id` (server pattern `[A-Za-z0-9-]{8,64}`) and
/// `X-App-Version` to every request.
class RequestHeadersInterceptor extends Interceptor {
  new({required this.appVersion, Random? random})
    : _random = random ?? Random.secure();

  final String appVersion;
  final Random _random;

  static const String requestIdHeader = 'X-Request-Id';
  static const String appVersionHeader = 'X-App-Version';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers.putIfAbsent(requestIdHeader, _newRequestId);
    options.headers[appVersionHeader] = appVersion;
    handler.next(options);
  }

  String _newRequestId() => List.generate(
    16,
    (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

/// Reports a request as slow after [threshold], healthy on any response and
/// unreachable when it fails without one (so the banner never sticks).
class ServerStatusInterceptor extends Interceptor {
  new({required this.listener, this.threshold = const Duration(seconds: 3)});

  final ServerStatusListener listener;
  final Duration threshold;
  final Map<RequestOptions, Timer> _timers = {};

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _timers.remove(options)?.cancel(); // a replay reuses the same options
    _timers[options] = Timer(threshold, listener.serverSlow);
    handler.next(options);
  }

  @override
  void onResponse(
    Response<Object?> response,
    ResponseInterceptorHandler handler,
  ) {
    _timers.remove(response.requestOptions)?.cancel();
    listener.serverHealthy();
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _timers.remove(err.requestOptions)?.cancel();
    if (err.response != null) {
      listener.serverHealthy();
    } else if (err.type != DioExceptionType.cancel) {
      // A retryable request re-reports `slow` from RetryInterceptor.
      listener.serverUnreachable();
    }
    handler.next(err);
  }
}

/// Retries network errors, timeouts and 502/503/504 with exponential backoff
/// for up to [maxElapsed] (~60 s covers a Render cold start, ADR 0009).
///
/// Only safe requests are retried: GET/HEAD/OPTIONS, or any request that
/// carries an `Idempotency-Key` header or is marked [repeatable]. PUT/DELETE
/// need one of these too: e.g. a timed-out `DELETE /v1/me` may already have
/// succeeded. 4xx is never retried.
class RetryInterceptor extends Interceptor {
  new({
    required this.dio,
    required this.listener,
    this.initialDelay = const Duration(seconds: 1),
    this.maxDelay = const Duration(seconds: 16),
    this.maxElapsed = const Duration(seconds: 60),
    Future<void> Function(Duration)? delay,
    DateTime Function()? now,
  }) : _delay = delay ?? Future<void>.delayed,
       _now = now ?? DateTime.now;

  final Dio dio;
  final ServerStatusListener listener;
  final Duration initialDelay;
  final Duration maxDelay;
  final Duration maxElapsed;
  final Future<void> Function(Duration) _delay;
  final DateTime Function() _now;

  static const String _attemptKey = 'nb.retry.attempt';
  static const String _startedKey = 'nb.retry.started';
  static const String idempotencyHeader = 'Idempotency-Key';
  static const String _repeatableKey = 'nb.retry.repeatable';
  static const Set<String> _safeMethods = {'GET', 'HEAD', 'OPTIONS'};

  /// Options for a write the server treats as idempotent without a key
  /// (e.g. get-or-create `POST /v1/auth/session`), so it is retried too.
  static Options repeatable() => Options(extra: {_repeatableKey: true});

  /// Delay before retry number [attempt] (0-based): 1, 2, 4, 8, 16, 16 … s.
  Duration backoffFor(int attempt) {
    final ms = initialDelay.inMilliseconds * pow(2, attempt);
    return Duration(milliseconds: min(ms.toInt(), maxDelay.inMilliseconds));
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    if (!_isRetryable(err)) return handler.next(err);

    final attempt = (options.extra[_attemptKey] as int?) ?? 0;
    final started = (options.extra[_startedKey] as DateTime?) ?? _now();
    final wait = backoffFor(attempt);
    if (_now().difference(started) + wait > maxElapsed) {
      listener.serverUnreachable();
      return handler.next(err);
    }

    listener.serverSlow();
    await _delay(wait);
    options.extra
      ..[_attemptKey] = attempt + 1
      ..[_startedKey] = started;
    try {
      final response = await dio.fetch<Object?>(options);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  bool _isRetryable(DioException err) {
    final options = err.requestOptions;
    final isSafe =
        _safeMethods.contains(options.method.toUpperCase()) ||
        options.headers.containsKey(idempotencyHeader) ||
        options.extra[_repeatableKey] == true;
    if (!isSafe) return false;
    return switch (err.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => true,
      DioExceptionType.badResponse => const {
        502,
        503,
        504,
      }.contains(err.response?.statusCode),
      _ => false,
    };
  }
}

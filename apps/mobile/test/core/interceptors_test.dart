import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/core/network/interceptors.dart';
import 'package:nearbae/core/network/server_status_listener.dart';

class _Listener implements ServerStatusListener {
  final events = <String>[];

  @override
  void serverHealthy() => events.add('healthy');

  @override
  void serverSlow() => events.add('slow');

  @override
  void serverUnreachable() => events.add('unreachable');
}

/// Answers with a queue of (status | exception) results.
class _Adapter implements HttpClientAdapter {
  new(this.script);

  final List<Object> script;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final next = script.isEmpty ? 200 : script.removeAt(0);
    if (next is DioExceptionType) {
      throw DioException(requestOptions: options, type: next);
    }
    return ResponseBody.fromString(
      jsonEncode({'ok': true}),
      next as int,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

({Dio dio, _Adapter adapter, _Listener listener, List<Duration> waits}) _setup(
  List<Object> script,
) {
  final dio = Dio(BaseOptions(baseUrl: 'http://api'));
  final adapter = _Adapter(script);
  final listener = _Listener();
  final waits = <Duration>[];
  var clock = DateTime(2026);
  dio
    ..httpClientAdapter = adapter
    ..interceptors.addAll([
      RequestHeadersInterceptor(appVersion: '1.2.3'),
      RetryInterceptor(
        dio: dio,
        listener: listener,
        delay: (d) async {
          waits.add(d);
          clock = clock.add(d);
        },
        now: () => clock,
      ),
    ]);
  return (dio: dio, adapter: adapter, listener: listener, waits: waits);
}

void main() {
  test('adds request id and app version headers', () async {
    final s = _setup([200]);
    await s.dio.get<Object?>('/health');
    final headers = s.adapter.requests.single.headers;
    expect(headers['X-App-Version'], '1.2.3');
    expect(headers['X-Request-Id'], matches(RegExp(r'^[a-f0-9]{32}$')));
  });

  test('keeps a caller-supplied request id', () async {
    final s = _setup([200]);
    await s.dio.get<Object?>(
      '/x',
      options: Options(headers: {'X-Request-Id': 'abcdef12'}),
    );
    expect(s.adapter.requests.single.headers['X-Request-Id'], 'abcdef12');
  });

  test('retries a GET through a cold start with exponential backoff', () async {
    final s = _setup([
      DioExceptionType.connectionTimeout,
      503,
      DioExceptionType.connectionError,
      200,
    ]);
    final response = await s.dio.get<Object?>('/v1/app/config');
    expect(response.statusCode, 200);
    expect(s.waits, const [
      Duration(seconds: 1),
      Duration(seconds: 2),
      Duration(seconds: 4),
    ]);
    expect(s.listener.events, ['slow', 'slow', 'slow']);
  });

  test('gives up after ~60 s and reports unreachable', () async {
    final s = _setup(List<Object>.filled(20, 503, growable: true));
    await expectLater(s.dio.get<Object?>('/x'), throwsA(isA<DioException>()));
    final total = s.waits.fold(Duration.zero, (a, b) => a + b);
    expect(total, lessThanOrEqualTo(const Duration(seconds: 60)));
    expect(s.waits, const [
      Duration(seconds: 1),
      Duration(seconds: 2),
      Duration(seconds: 4),
      Duration(seconds: 8),
      Duration(seconds: 16),
      Duration(seconds: 16),
    ]);
    expect(s.listener.events.last, 'unreachable');
  });

  test('never retries 4xx', () async {
    final s = _setup([404]);
    await expectLater(s.dio.get<Object?>('/x'), throwsA(isA<DioException>()));
    expect(s.adapter.requests, hasLength(1));
  });

  test('does not retry a POST without an Idempotency-Key', () async {
    final s = _setup([503, 200]);
    await expectLater(s.dio.post<Object?>('/x'), throwsA(isA<DioException>()));
    expect(s.adapter.requests, hasLength(1));
  });

  test('does not retry a DELETE without an Idempotency-Key', () async {
    final s = _setup([DioExceptionType.receiveTimeout, 200]);
    await expectLater(
      s.dio.delete<Object?>('/v1/me'),
      throwsA(isA<DioException>()),
    );
    expect(s.adapter.requests, hasLength(1));
  });

  test('ServerStatusInterceptor reports unreachable when a request fails '
      'without a response', () async {
    final listener = _Listener();
    final dio = Dio(BaseOptions(baseUrl: 'http://api'))
      ..httpClientAdapter = _Adapter([DioExceptionType.connectionError])
      ..interceptors.add(ServerStatusInterceptor(listener: listener));
    await expectLater(dio.post<Object?>('/x'), throwsA(isA<DioException>()));
    expect(listener.events, ['unreachable']);
  });

  test('retries a POST that carries an Idempotency-Key', () async {
    final s = _setup([503, 200]);
    final r = await s.dio.post<Object?>(
      '/x',
      options: Options(headers: {'Idempotency-Key': 'k-123'}),
    );
    expect(r.statusCode, 200);
    expect(s.adapter.requests, hasLength(2));
  });

  test(
    'retries a POST marked as safe to repeat through a cold start',
    () async {
      final s = _setup([DioExceptionType.receiveTimeout, 503, 200]);
      final r = await s.dio.post<Object?>(
        '/x',
        options: RetryInterceptor.repeatable(),
      );
      expect(r.statusCode, 200);
      expect(s.adapter.requests, hasLength(3));
    },
  );

  test('ServerStatusInterceptor reports slow then healthy', () {
    fakeAsync((async) {
      final listener = _Listener();
      final dio = Dio(BaseOptions(baseUrl: 'http://api'))
        ..httpClientAdapter = _DelayedAdapter(const Duration(seconds: 5))
        ..interceptors.add(ServerStatusInterceptor(listener: listener));
      dio.get<Object?>('/x').ignore();
      async.elapse(const Duration(seconds: 4));
      expect(listener.events, ['slow']);
      async.elapse(const Duration(seconds: 2));
      expect(listener.events, ['slow', 'healthy']);
    });
  });
}

class _DelayedAdapter implements HttpClientAdapter {
  new(this.delay);

  final Duration delay;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await Future<void>.delayed(delay);
    return ResponseBody.fromString(
      '{}',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

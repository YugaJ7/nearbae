import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/core/network/auth_interceptor.dart';

class _Credentials implements RequestCredentials {
  new({this.idTokens = const ['id-1']});

  final List<String?> idTokens;
  final String appCheck = 'ac-1';
  final forceRefreshCalls = <bool>[];
  bool throwAppCheck = false;
  Completer<void>? refreshGate;

  @override
  Future<String?> idToken({bool forceRefresh = false}) async {
    forceRefreshCalls.add(forceRefresh);
    if (forceRefresh) await refreshGate?.future;
    return idTokens[(forceRefreshCalls.length - 1).clamp(
      0,
      idTokens.length - 1,
    )];
  }

  @override
  Future<String?> appCheckToken() async {
    if (throwAppCheck) throw StateError('play integrity unavailable');
    return appCheck;
  }
}

/// Answers with a queue of (status, error code) pairs.
class _Adapter implements HttpClientAdapter {
  new(this.script);

  final List<(int, String?)> script;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final (status, code) = script.isEmpty ? (200, null) : script.removeAt(0);
    final body = code == null
        ? {'ok': true}
        : {
            'error': {
              'code': code,
              'message': 'x',
              'details': <String, Object>{},
            },
          };
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

({Dio dio, _Adapter adapter}) _setup(
  _Credentials credentials, [
  List<(int, String?)> script = const [],
]) {
  final dio = Dio(BaseOptions(baseUrl: 'http://api'));
  final adapter = _Adapter([...script]);
  dio
    ..httpClientAdapter = adapter
    ..interceptors.add(AuthInterceptor(dio: dio, credentials: credentials));
  return (dio: dio, adapter: adapter);
}

void main() {
  const auth = AuthInterceptor.authorizationHeader;
  const appCheck = AuthInterceptor.appCheckHeader;

  test('adds bearer ID token and App Check token', () async {
    final s = _setup(_Credentials());

    await s.dio.get<Object?>('/v1/me');

    final headers = s.adapter.requests.single.headers;
    expect(headers[auth], 'Bearer id-1');
    expect(headers[appCheck], 'ac-1');
  });

  test('omits headers when signed out and App Check fails', () async {
    final credentials = _Credentials(idTokens: const [null])
      ..throwAppCheck = true;
    final s = _setup(credentials);

    await s.dio.get<Object?>('/v1/app/config');

    final headers = s.adapter.requests.single.headers;
    expect(headers.containsKey(auth), isFalse);
    expect(headers.containsKey(appCheck), isFalse);
  });

  test(
    'drops a caller-supplied Authorization header when signed out',
    () async {
      final s = _setup(_Credentials(idTokens: const [null]));

      await s.dio.get<Object?>(
        '/v1/me',
        options: Options(headers: {auth: 'Bearer forged'}),
      );

      expect(s.adapter.requests.single.headers.containsKey(auth), isFalse);
    },
  );

  test('on 401 UNAUTHENTICATED refreshes the token and replays once', () async {
    final credentials = _Credentials(idTokens: const ['stale', 'fresh']);
    final s = _setup(credentials, [(401, 'UNAUTHENTICATED'), (200, null)]);

    final response = await s.dio.get<Object?>('/v1/me');

    expect(response.statusCode, 200);
    expect(s.adapter.requests, hasLength(2));
    expect(s.adapter.requests.last.headers[auth], 'Bearer fresh');
    expect(credentials.forceRefreshCalls, [false, true]);
  });

  test('does not replay a second time', () async {
    final s = _setup(_Credentials(), [
      (401, 'UNAUTHENTICATED'),
      (401, 'UNAUTHENTICATED'),
    ]);

    await expectLater(
      s.dio.get<Object?>('/v1/me'),
      throwsA(
        isA<DioException>().having(
          (e) => e.response?.statusCode,
          'status',
          401,
        ),
      ),
    );
    expect(s.adapter.requests, hasLength(2));
  });

  test('does not replay other 401 codes or when signed out', () async {
    final signedIn = _setup(_Credentials(), [(401, 'session_required')]);
    final signedOut = _setup(_Credentials(idTokens: const [null]), [
      (401, 'UNAUTHENTICATED'),
    ]);

    for (final s in [signedIn, signedOut]) {
      await expectLater(
        s.dio.get<Object?>('/v1/me'),
        throwsA(isA<DioException>()),
      );
      expect(s.adapter.requests, hasLength(1));
    }
  });

  test('NoRequestCredentials returns no tokens', () async {
    const none = NoRequestCredentials();

    expect(await none.idToken(forceRefresh: true), isNull);
    expect(await none.appCheckToken(), isNull);
  });

  test('never sends tokens to another host', () async {
    final s = _setup(_Credentials());

    await s.dio.get<Object?>('https://evil.example/steal');

    final headers = s.adapter.requests.single.headers;
    expect(headers.containsKey(auth), isFalse);
    expect(headers.containsKey(appCheck), isFalse);
  });

  test('concurrent 401s share one forced refresh', () async {
    final gate = Completer<void>();
    final credentials = _Credentials(
      idTokens: const ['stale', 'stale', 'fresh'],
    )..refreshGate = gate;
    final s = _setup(credentials, [
      (401, 'UNAUTHENTICATED'),
      (401, 'UNAUTHENTICATED'),
    ]);

    final both = Future.wait([
      s.dio.get<Object?>('/v1/me'),
      s.dio.get<Object?>('/v1/me'),
    ]);
    await pumpEventQueue();
    gate.complete();
    await both;

    expect(credentials.forceRefreshCalls.where((f) => f), hasLength(1));
    expect(s.adapter.requests, hasLength(4));
  });
}

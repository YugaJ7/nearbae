import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/network/failure_mapper.dart';

DioException _bad(int status, Object? data) {
  final options = RequestOptions(path: '/x');
  return DioException.badResponse(
    statusCode: status,
    requestOptions: options,
    response: Response(requestOptions: options, statusCode: status, data: data),
  );
}

void main() {
  group('Result', () {
    test('fold and map', () {
      const Result<int, String> ok = Ok(2);
      const Result<int, String> err = Err('boom');
      expect(ok.map((v) => v * 2), const Ok<int, String>(4));
      expect(err.map((v) => v * 2), const Err<int, String>('boom'));
      expect(ok.fold((v) => 'v$v', (e) => e), 'v2');
      expect(err.fold((v) => 'v$v', (e) => e), 'boom');
      expect(ok.isOk, isTrue);
      expect(err.isOk, isFalse);
    });
  });

  group('mapDioException', () {
    test('reads the error envelope code and details', () {
      final failure = mapDioException(
        _bad(429, {
          'error': {
            'code': 'THROTTLED',
            'message': 'slow down',
            'details': {'retryAfterS': 30},
          },
        }),
      );
      expect(failure, isA<ApiFailure>());
      failure as ApiFailure;
      expect(failure.code, 'THROTTLED');
      expect(failure.statusCode, 429);
      expect(failure.details['retryAfterS'], 30);
    });

    test('recognises auth and update-required codes', () {
      final auth = mapDioException(
        _bad(401, {
          'error': {'code': 'UNAUTHENTICATED', 'message': 'x'},
        }),
      ) as ApiFailure;
      expect(auth.isUnauthenticated, isTrue);
      final update = mapDioException(
        _bad(426, {
          'error': {'code': 'UPDATE_REQUIRED', 'message': 'x'},
        }),
      ) as ApiFailure;
      expect(update.isUpdateRequired, isTrue);
    });

    test('5xx without an envelope means the server is unavailable', () {
      expect(
        mapDioException(_bad(503, '<html>')),
        const ServerUnavailableFailure(),
      );
    });

    test('other responses without an envelope fall back to UNKNOWN', () {
      expect(
        mapDioException(_bad(418, 'teapot')),
        const ApiFailure(statusCode: 418, code: 'UNKNOWN'),
      );
    });

    test('connection errors and timeouts', () {
      final o = RequestOptions(path: '/x');
      expect(
        mapDioException(
          DioException.connectionError(requestOptions: o, reason: 'x'),
        ),
        const NetworkFailure(),
      );
      expect(
        mapDioException(
          DioException.receiveTimeout(
            timeout: const Duration(seconds: 1),
            requestOptions: o,
          ),
        ),
        const ServerUnavailableFailure(),
      );
      expect(
        mapDioException(
          DioException(requestOptions: o, error: StateError('x')),
        ),
        isA<UnknownFailure>(),
      );
    });
  });
}

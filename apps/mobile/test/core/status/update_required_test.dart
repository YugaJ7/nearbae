import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/core/network/update_required_interceptor.dart';
import 'package:nearbae/core/status/update_required_notifier.dart';

class _Answer implements HttpClientAdapter {
  new(this.status, this.code);

  final int status;
  final String code;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    jsonEncode({
      'error': {'code': code, 'message': 'x', 'details': <String, Object?>{}},
    }),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}

void main() {
  late UpdateRequiredNotifier notifier;

  setUp(() => notifier = UpdateRequiredNotifier());
  tearDown(() => notifier.dispose());

  Future<void> request(int status, String code) async {
    final dio = Dio()
      ..httpClientAdapter = _Answer(status, code)
      ..interceptors.add(
        UpdateRequiredInterceptor(onUpdateRequired: notifier.markRequired),
      );
    await expectLater(
      dio.get<Object?>('https://api.test/x'),
      throwsA(isA<DioException>()),
    );
  }

  test('only UPDATE_REQUIRED turns the gate on', () async {
    await request(403, 'ACCOUNT_SUSPENDED');
    expect(notifier.value, isFalse);
    await request(426, 'UPDATE_REQUIRED');
    expect(notifier.value, isTrue);
  });
}

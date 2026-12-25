import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/account/data/api_account_repository.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

class _MockMeClient extends Mock implements api.MeClient;

DioException _refused(int status, String code) {
  final options = RequestOptions();
  return DioException.badResponse(
    statusCode: status,
    requestOptions: options,
    response: Response<Object?>(
      requestOptions: options,
      statusCode: status,
      data: {
        'error': {'code': code, 'message': 'x', 'details': <String, Object?>{}},
      },
    ),
  );
}

void main() {
  late _MockMeClient client;
  late ApiAccountRepository repo;

  setUp(() {
    client = _MockMeClient();
    repo = ApiAccountRepository.forTesting(client);
  });

  test('an account that is already gone counts as deleted', () async {
    when(client.deleteMe).thenThrow(_refused(403, 'ACCOUNT_DELETED'));
    expect(await repo.deleteAccount(), isA<Ok<void, AppFailure>>());
  });

  test('any other refusal is a failure', () async {
    when(client.deleteMe).thenThrow(_refused(401, 'UNAUTHENTICATED'));
    expect(
      await repo.deleteAccount(),
      isA<Err<void, AppFailure>>().having(
        (e) => e.error,
        'error',
        const ApiFailure(statusCode: 401, code: 'UNAUTHENTICATED'),
      ),
    );
  });
}

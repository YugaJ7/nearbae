import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:meta/meta.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/network/failure_mapper.dart';
import 'package:nearbae/features/account/domain/account_repository.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

/// [AccountRepository] backed by the generated [api.MeClient].
@LazySingleton(as: AccountRepository)
final class ApiAccountRepository implements AccountRepository {
  /// Creates an [ApiAccountRepository].
  new(api.NearbaeApiClient apiClient) : _client = apiClient.me;

  /// Creates an [ApiAccountRepository] for unit tests.
  @visibleForTesting
  new forTesting(this._client);

  final api.MeClient _client;

  @override
  Future<Result<void, AppFailure>> deleteAccount() async {
    try {
      await _client.deleteMe();
      return const Ok(null);
    } on DioException catch (e) {
      final failure = mapDioException(e);
      // The answer to an earlier try may have been lost.
      if (failure case ApiFailure(code: 'ACCOUNT_DELETED')) {
        return const Ok(null);
      }
      return Err(failure);
    }
  }
}

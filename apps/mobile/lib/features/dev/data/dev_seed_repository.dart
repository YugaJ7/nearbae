import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:meta/meta.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/network/failure_mapper.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

/// Repository wrapping [api.DevClient] for debug/profile seed actions.
@lazySingleton
final class DevSeedRepository {
  /// Creates a [DevSeedRepository].
  new(api.NearbaeApiClient apiClient) : _client = apiClient.dev;

  /// Creates a [DevSeedRepository] backed by a custom [api.DevClient] for
  /// tests.
  @visibleForTesting
  new forTesting(this._client);

  final api.DevClient _client;

  /// Seeds [count] fake neighbours around [at] within [radiusM].
  Future<Result<int, AppFailure>> seed({
    required GeoPoint at,
    int count = 5,
    api.RadiusM radiusM = api.RadiusM.field500,
  }) async {
    try {
      final response = await _client.devSeed(
        body: api.DevSeedRequest(
          lat: at.lat,
          lng: at.lng,
          count: count,
          radiusM: radiusM,
        ),
      );
      return Ok(response.intentIds.length);
    } on DioException catch (e) {
      return Err(mapDioException(e));
    } on FormatException catch (e) {
      return Err(UnknownFailure(e));
    }
  }

  /// Clears all seeded users and their intents on the local server.
  Future<Result<void, AppFailure>> clear() async {
    try {
      await _client.devSeedClear();
      return const Ok(null);
    } on DioException catch (e) {
      return Err(mapDioException(e));
    } on FormatException catch (e) {
      return Err(UnknownFailure(e));
    }
  }
}

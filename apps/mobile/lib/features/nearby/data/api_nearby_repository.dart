import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:meta/meta.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/network/failure_mapper.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae/features/nearby/data/nearby_mapper.dart';
import 'package:nearbae/features/nearby/domain/nearby_person.dart';
import 'package:nearbae/features/nearby/domain/nearby_repository.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

/// [NearbyRepository] backed by the generated [api.NearbyClient].
@LazySingleton(as: NearbyRepository)
final class ApiNearbyRepository implements NearbyRepository {
  new(api.NearbaeApiClient apiClient) : _client = apiClient.nearby;

  @visibleForTesting
  new forTesting(this._client);

  final api.NearbyClient _client;

  @override
  Future<Result<List<NearbyPerson>, AppFailure>> list({
    required int radiusM,
    required GeoPoint at,
  }) async {
    try {
      final response = await _client.listNearby();
      return Ok(response.items.map((item) => item.toDomain()).toList());
    } on DioException catch (e) {
      return Err(mapDioException(e));
    } on FormatException catch (e) {
      return Err(UnknownFailure(e));
    }
  }
}

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:meta/meta.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/network/failure_mapper.dart';
import 'package:nearbae/features/match/data/match_mapper.dart';
import 'package:nearbae/features/match/domain/match_group.dart';
import 'package:nearbae/features/match/domain/match_repository.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

/// [MatchRepository] backed by [api.GroupsClient].
@LazySingleton(as: MatchRepository)
final class ApiMatchRepository implements MatchRepository {
  /// Creates an [ApiMatchRepository].
  new(api.NearbaeApiClient apiClient) : _client = apiClient.groups;

  /// Creates an [ApiMatchRepository] for unit tests.
  @visibleForTesting
  new forTesting(this._client);

  final api.GroupsClient _client;

  @override
  Future<Result<MatchGroup, AppFailure>> getGroup(String groupId) async {
    try {
      final response = await _client.getGroup(groupId: api.ObjectId(groupId));
      return Ok(response.toMatchGroup());
    } on DioException catch (e) {
      return Err(mapDioException(e));
    } on FormatException catch (e) {
      return Err(UnknownFailure(e));
    }
  }
}

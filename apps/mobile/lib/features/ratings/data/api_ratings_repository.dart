import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:meta/meta.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/network/failure_mapper.dart';
import 'package:nearbae/features/ratings/data/ratings_mapper.dart';
import 'package:nearbae/features/ratings/domain/rating_prompt.dart';
import 'package:nearbae/features/ratings/domain/ratings_repository.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

/// [RatingsRepository] backed by the generated [api.MeClient].
@LazySingleton(as: RatingsRepository)
final class ApiRatingsRepository implements RatingsRepository {
  /// Creates an [ApiRatingsRepository].
  new(api.NearbaeApiClient apiClient) : _client = apiClient.me;

  /// Creates an [ApiRatingsRepository] for unit tests.
  @visibleForTesting
  new forTesting(this._client);

  final api.MeClient _client;

  @override
  Future<Result<List<RatingPrompt>, AppFailure>> listPrompts() =>
      _guard(() async {
        final response = await _client.listRatingPrompts();
        return [for (final item in response.items) item.toDomain()];
      });

  @override
  Future<Result<void, AppFailure>> submitRatings({
    required String promptId,
    required List<MemberRatingInput> ratings,
  }) => _guard(
    () => _client.submitRatings(
      promptId: api.ObjectId(promptId),
      body: api.RatingsRequest(
        ratings: [for (final rating in ratings) rating.toApi()],
      ),
    ),
  );

  @override
  Future<Result<void, AppFailure>> skipPrompt(String promptId) =>
      _guard(() => _client.skipRatings(promptId: api.ObjectId(promptId)));

  Future<Result<T, AppFailure>> _guard<T>(Future<T> Function() run) async {
    try {
      return Ok(await run());
    } on DioException catch (e) {
      return Err(mapDioException(e));
    } on FormatException catch (e) {
      return Err(UnknownFailure(e));
    }
  }
}

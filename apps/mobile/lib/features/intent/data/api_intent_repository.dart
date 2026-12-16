import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:meta/meta.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/network/failure_mapper.dart';
import 'package:nearbae/features/intent/data/intent_mapper.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/intent/domain/intent_repository.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

/// [IntentRepository] backed by the generated [api.IntentsClient].
@LazySingleton(as: IntentRepository)
final class ApiIntentRepository implements IntentRepository {
  new(api.NearbaeApiClient apiClient) : _client = apiClient.intents;

  @visibleForTesting
  new forTesting(this._client);

  final api.IntentsClient _client;

  @override
  Future<Result<LiveIntent, AppFailure>> create(IntentDraft draft) =>
      _guard(() async {
        final response = await _client.createIntent(body: draft.toCreateApi());
        return response.toDomain();
      });

  @override
  Future<Result<LiveIntent?, AppFailure>> current() => _guard(() async {
    final response = await _client.getMyIntent();
    return response?.toDomain();
  });

  @override
  Future<Result<LiveIntent, AppFailure>> update(
    String id,
    IntentDraft draft, {
    bool moveLocation = false,
  }) => _guard(() async {
    final response = await _client.updateIntent(
      intentId: api.ObjectId(id),
      body: draft.toUpdateApi(moveLocation: moveLocation),
    );
    return response.toDomain();
  });

  @override
  Future<Result<LiveIntent, AppFailure>> setRadius(
    String id,
    RadiusM radiusM,
  ) => _guard(() async {
    final response = await _client.updateIntent(
      intentId: api.ObjectId(id),
      body: api.IntentUpdateRequest(radiusM: radiusM.toApi()),
    );
    return response.toDomain();
  });

  @override
  Future<Result<void, AppFailure>> stop(String id) => _guard(() async {
    await _client.stopIntent(intentId: api.ObjectId(id));
  });

  @override
  Future<Result<LiveIntent, AppFailure>> renew(String id) => _guard(() async {
    final response = await _client.renewIntent(intentId: api.ObjectId(id));
    return response.toDomain();
  });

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

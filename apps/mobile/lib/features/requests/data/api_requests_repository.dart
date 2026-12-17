import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:meta/meta.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/network/failure_mapper.dart';
import 'package:nearbae/features/requests/data/requests_mapper.dart';
import 'package:nearbae/features/requests/domain/join_request.dart';
import 'package:nearbae/features/requests/domain/requests_repository.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

/// [RequestsRepository] backed by the generated [api.RequestsClient].
@LazySingleton(as: RequestsRepository)
final class ApiRequestsRepository implements RequestsRepository {
  /// Creates an [ApiRequestsRepository].
  new(api.NearbaeApiClient apiClient) : _client = apiClient.requests;

  /// Creates an [ApiRequestsRepository] for unit tests.
  @visibleForTesting
  new forTesting(this._client);

  final api.RequestsClient _client;

  @override
  Future<Result<JoinRequest, AppFailure>> sendRequest(String toIntentId) =>
      _guard(() async {
        final response = await _client.sendRequest(
          body: api.RequestCreateRequest(toIntentId: api.ObjectId(toIntentId)),
        );
        return response.toDomain();
      });

  @override
  Future<Result<List<JoinRequest>, AppFailure>> listPending(
    RequestDirection direction,
  ) => _guard(() async {
    final response = await _client.listRequests(
      direction: direction.toApi(),
      status: api.RequestStatus.pending,
    );
    return [for (final item in response.items) item.toDomain()];
  });

  @override
  Future<Result<JoinRequest, AppFailure>> getRequest(String requestId) =>
      _guard(() async {
        final response = await _client.getRequest(
          requestId: api.ObjectId(requestId),
        );
        return response.toDomain();
      });

  @override
  Future<Result<RequestAcceptance, AppFailure>> acceptRequest(
    String requestId,
  ) => _guard(() async {
    final response = await _client.acceptRequest(
      requestId: api.ObjectId(requestId),
    );
    return response.toDomain();
  });

  @override
  Future<Result<JoinRequest, AppFailure>> declineRequest(String requestId) =>
      _guard(() async {
        final response = await _client.declineRequest(
          requestId: api.ObjectId(requestId),
        );
        return response.toDomain();
      });

  @override
  Future<Result<JoinRequest, AppFailure>> cancelRequest(String requestId) =>
      _guard(() async {
        final response = await _client.cancelRequest(
          requestId: api.ObjectId(requestId),
        );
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

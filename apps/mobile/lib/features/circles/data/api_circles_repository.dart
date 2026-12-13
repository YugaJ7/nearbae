import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:meta/meta.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/network/failure_mapper.dart';
import 'package:nearbae/features/circles/data/circle_mapper.dart';
import 'package:nearbae/features/circles/domain/circle.dart';
import 'package:nearbae/features/circles/domain/circles_repository.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

/// [CirclesRepository] backed by the generated [api.CirclesClient].
@LazySingleton(as: CirclesRepository)
final class ApiCirclesRepository implements CirclesRepository {
  new(api.NearbaeApiClient apiClient) : _client = apiClient.circles;

  @visibleForTesting
  new forTesting(this._client);

  final api.CirclesClient _client;

  @override
  Future<Result<List<Circle>, AppFailure>> search({
    String? query,
    GeoPoint? near,
  }) async {
    try {
      final roundedNear = near == null
          ? null
          : GeoPoint.rounded(near.lat, near.lng).toQuery();
      final response = await _client.searchCircles(
        query2: query,
        near: roundedNear,
      );
      return Ok(response.items.map((item) => item.toDomain()).toList());
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<List<MyCircle>, AppFailure>> mine() async {
    try {
      final response = await _client.listMyCircles();
      return Ok(response.items.map((item) => item.toDomain()).toList());
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<MyCircle, AppFailure>> create(NewCircle draft) async {
    try {
      final response = await _client.createCircle(body: draft.toApi());
      return Ok(response.toDomain());
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<Circle, AppFailure>> preview(String code) async {
    try {
      final response = await _client.previewInvite(
        code: api.InviteCodeValue(code),
      );
      return Ok(response.toDomain());
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<MyCircle, AppFailure>> join(
    String circleId,
    String code,
  ) async {
    try {
      final response = await _client.joinCircle(
        circleId: api.ObjectId(circleId),
        body: api.JoinCircleRequest(code: api.InviteCodeValue(code)),
      );
      return Ok(response.toDomain());
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<List<MyCircle>, AppFailure>> joinByEmail() async {
    try {
      final response = await _client.joinCirclesByEmail();
      return Ok(response.joined.map((item) => item.toDomain()).toList());
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<void, AppFailure>> leave(String circleId) async {
    try {
      await _client.leaveCircle(circleId: api.ObjectId(circleId));
      return const Ok(null);
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }

  @override
  Future<Result<InviteLink, AppFailure>> inviteLink(String circleId) async {
    try {
      final response = await _client.getInviteLink(
        circleId: api.ObjectId(circleId),
      );
      return Ok(response.toDomain());
    } on DioException catch (e) {
      return Err(mapDioException(e));
    }
  }
}

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:meta/meta.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/network/failure_mapper.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/features/circles/data/circle_mapper.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae/features/group/data/group_mapper.dart';
import 'package:nearbae/features/group/domain/group.dart';
import 'package:nearbae/features/group/domain/group_change.dart';
import 'package:nearbae/features/group/domain/group_repository.dart';
import 'package:nearbae/features/intent/data/intent_mapper.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

/// [GroupRepository] backed by the generated [api.GroupsClient] and the
/// realtime `group.updated` stream.
@LazySingleton(as: GroupRepository)
final class ApiGroupRepository implements GroupRepository {
  /// Creates an [ApiGroupRepository].
  new(api.NearbaeApiClient apiClient, this._realtime)
    : _client = apiClient.groups;

  /// Creates an [ApiGroupRepository] for unit tests.
  @visibleForTesting
  new forTesting(this._client, this._realtime);

  final api.GroupsClient _client;
  final RealtimeClient _realtime;

  @override
  Future<Result<Group, AppFailure>> getGroup(String groupId) =>
      _guard(() async {
        final response = await _client.getGroup(groupId: api.ObjectId(groupId));
        return response.toDomain();
      });

  @override
  Stream<GroupChange> changes(String groupId) => _realtime.groupUpdated
      .where((event) => event.data.groupId.value == groupId)
      .map((event) => event.data.toDomain());

  @override
  Future<Result<Group, AppFailure>> becomeHost(String groupId) => _guard(
    () async {
      final response = await _client.becomeHost(groupId: api.ObjectId(groupId));
      return response.toDomain();
    },
  );

  @override
  Future<Result<Group, AppFailure>> setMeetingPoint(
    String groupId, {
    required String label,
    String? note,
  }) => _guard(() async {
    final response = await _client.setMeetingPoint(
      groupId: api.ObjectId(groupId),
      body: api.MeetingPointRequest(label: label, note: note),
    );
    return response.toDomain();
  });

  @override
  Future<Result<Group, AppFailure>> setMyItems(
    String groupId, {
    required List<GroupItem> items,
    int? shareInr,
  }) => _guard(() async {
    final response = await _client.setMyItems(
      groupId: api.ObjectId(groupId),
      body: api.MyItemsRequest(
        items: [for (final item in items) item.toApi()],
        shareInr: shareInr == null ? null : api.Inr(shareInr),
      ),
    );
    return response.toDomain();
  });

  @override
  Future<Result<Group, AppFailure>> markPayment(
    String groupId, {
    required GroupPaymentMethod method,
  }) => _guard(() async {
    final response = await _client.markMyPayment(
      groupId: api.ObjectId(groupId),
      body: api.PaymentMarkRequest(
        method: method.toApi(),
        status: method == GroupPaymentMethod.upi
            ? api.PaymentMarkRequestStatus.sent
            : null,
      ),
    );
    return response.toDomain();
  });

  @override
  Future<Result<Group, AppFailure>> confirmPayment(
    String groupId, {
    required String userId,
  }) => _guard(() async {
    final response = await _client.confirmPayment(
      groupId: api.ObjectId(groupId),
      userId: api.ObjectId(userId),
    );
    return response.toDomain();
  });

  @override
  Future<Result<Group, AppFailure>> rejectPayment(
    String groupId, {
    required String userId,
  }) => _guard(() async {
    final response = await _client.rejectPayment(
      groupId: api.ObjectId(groupId),
      userId: api.ObjectId(userId),
    );
    return response.toDomain();
  });

  @override
  Future<Result<void, AppFailure>> remindPayment(
    String groupId, {
    required String userId,
  }) => _guard(() async {
    await _client.remindPayment(
      groupId: api.ObjectId(groupId),
      userId: api.ObjectId(userId),
    );
  });

  @override
  Future<Result<Group, AppFailure>> markItemUnavailable(
    String groupId, {
    required String userId,
  }) => _guard(() async {
    final response = await _client.markItemUnavailable(
      groupId: api.ObjectId(groupId),
      userId: api.ObjectId(userId),
    );
    return response.toDomain();
  });

  @override
  Future<Result<Group, AppFailure>> markOrderPlaced(String groupId) =>
      _guard(() async {
        final response = await _client.markOrderPlaced(
          groupId: api.ObjectId(groupId),
        );
        return response.toDomain();
      });

  @override
  Future<Result<Group, AppFailure>> markReceived(String groupId) =>
      _guard(() async {
        final response = await _client.markReceived(
          groupId: api.ObjectId(groupId),
        );
        return response.toDomain();
      });

  @override
  Future<Result<Group, AppFailure>> leave(String groupId) => _guard(() async {
    final response = await _client.leaveGroup(groupId: api.ObjectId(groupId));
    return response.toDomain();
  });

  @override
  Future<Result<void, AppFailure>> close(String groupId) =>
      _guard(() => _client.closeGroup(groupId: api.ObjectId(groupId)));

  @override
  Future<Result<LiveIntent, AppFailure>> findMore(
    String groupId, {
    required double lat,
    required double lng,
    String? landmark,
  }) => _guard(() async {
    final response = await _client.findMore(
      groupId: api.ObjectId(groupId),
      body: api.FindMoreRequest(
        location: GeoPoint.rounded(lat, lng).toApi(),
        landmark: landmark,
      ),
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

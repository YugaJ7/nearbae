import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:meta/meta.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/network/failure_mapper.dart';
import 'package:nearbae/core/network/interceptors.dart';
import 'package:nearbae/features/safety/domain/blocked_user.dart';
import 'package:nearbae/features/safety/domain/report_reason.dart';
import 'package:nearbae/features/safety/domain/safety_repository.dart';
import 'package:nearbae/features/session/data/session_mapper.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

/// [SafetyRepository] backed by the generated [api.SafetyClient].
@LazySingleton(as: SafetyRepository)
final class ApiSafetyRepository implements SafetyRepository {
  /// Creates an [ApiSafetyRepository].
  new(api.NearbaeApiClient apiClient) : _client = apiClient.safety;

  /// Creates an [ApiSafetyRepository] for unit tests.
  @visibleForTesting
  new forTesting(this._client);

  final api.SafetyClient _client;

  @override
  Future<Result<List<BlockedUser>, AppFailure>> blockedUsers() => _guard(
    () async => [
      for (final block in (await _client.listBlocks()).items)
        BlockedUser(
          id: block.user.id.value,
          name: block.user.name,
          avatarColor: block.user.avatar.toDomainColor(),
        ),
    ],
  );

  // Block and unblock are idempotent on the server, so they may be repeated
  // while it wakes up.
  @override
  Future<Result<void, AppFailure>> block(String userId) => _guard(
    () => _client.blockUser(
      body: api.BlockRequest(userId: api.ObjectId(userId)),
      options: RetryInterceptor.repeatable(),
    ),
  );

  @override
  Future<Result<void, AppFailure>> unblock(String userId) => _guard(
    () => _client.unblockUser(
      userId: api.ObjectId(userId),
      options: RetryInterceptor.repeatable(),
    ),
  );

  @override
  Future<Result<void, AppFailure>> report({
    required String userId,
    required ReportReason reason,
    String? groupId,
    String? details,
  }) => _guard(
    () => _client.reportUser(
      body: api.ReportRequest(
        targetUserId: api.ObjectId(userId),
        groupId: groupId == null ? null : api.ObjectId(groupId),
        reason: _toApi(reason),
        details: details,
      ),
    ),
  );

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

api.ReportReason _toApi(ReportReason reason) => switch (reason) {
  ReportReason.harassment => api.ReportReason.harassment,
  ReportReason.unsafeBehaviour => api.ReportReason.unsafeBehaviour,
  ReportReason.noShow => api.ReportReason.noShow,
  ReportReason.paymentIssue => api.ReportReason.paymentIssue,
  ReportReason.fakeProfile => api.ReportReason.fakeProfile,
  ReportReason.underage => api.ReportReason.underage,
  ReportReason.spam => api.ReportReason.spam,
  ReportReason.other => api.ReportReason.other,
};

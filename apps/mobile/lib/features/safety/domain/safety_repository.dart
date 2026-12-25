import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/safety/domain/blocked_user.dart';
import 'package:nearbae/features/safety/domain/report_reason.dart';

/// Blocks and reports of the signed-in user.
abstract interface class SafetyRepository {
  /// Everyone the user has blocked, newest first.
  Future<Result<List<BlockedUser>, AppFailure>> blockedUsers();

  /// Blocks [userId]. Blocking twice is fine.
  Future<Result<void, AppFailure>> block(String userId);

  /// Unblocks [userId]. Unblocking twice is fine.
  Future<Result<void, AppFailure>> unblock(String userId);

  /// Reports [userId], with the shared [groupId] when there is one.
  Future<Result<void, AppFailure>> report({
    required String userId,
    required ReportReason reason,
    String? groupId,
    String? details,
  });
}

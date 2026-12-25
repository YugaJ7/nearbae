import 'dart:async';

import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/safety/domain/blocked_user.dart';
import 'package:nearbae/features/safety/domain/report_reason.dart';
import 'package:nearbae/features/safety/domain/safety_repository.dart';

/// Recorded report call.
typedef SentReport = ({
  String userId,
  String? groupId,
  ReportReason reason,
  String? details,
});

/// In-memory [SafetyRepository]; set [failure] to make every call fail.
class FakeSafetyRepository implements SafetyRepository {
  /// Creates a [FakeSafetyRepository].
  new({List<BlockedUser> blocked = const []}) : blocked = [...blocked];

  List<BlockedUser> blocked;
  final List<SentReport> reports = [];
  final List<String> blockCalls = [];
  AppFailure? failure;

  /// When set, block and report answer only once this completes.
  Completer<void>? gate;

  Result<T, AppFailure> _answer<T>(T Function() run) => switch (failure) {
    final error? => Err(error),
    null => Ok(run()),
  };

  @override
  Future<Result<List<BlockedUser>, AppFailure>> blockedUsers() async =>
      _answer(() => [...blocked]);

  @override
  Future<Result<void, AppFailure>> block(String userId) async {
    await gate?.future;
    return _answer(() => blockCalls.add(userId));
  }

  @override
  Future<Result<void, AppFailure>> unblock(String userId) async => _answer(
    () => blocked = [
      for (final user in blocked)
        if (user.id != userId) user,
    ],
  );

  @override
  Future<Result<void, AppFailure>> report({
    required String userId,
    required ReportReason reason,
    String? groupId,
    String? details,
  }) async => _answer(
    () => reports.add((
      userId: userId,
      groupId: groupId,
      reason: reason,
      details: details,
    )),
  );
}

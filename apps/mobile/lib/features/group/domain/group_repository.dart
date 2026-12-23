import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/group/domain/group.dart';
import 'package:nearbae/features/group/domain/group_change.dart';
import 'package:nearbae/features/intent/domain/intent.dart';

/// Repository for pooled order group lifecycle, items, and payments.
abstract interface class GroupRepository {
  /// Fetches the current snapshot of [groupId].
  Future<Result<Group, AppFailure>> getGroup(String groupId);

  /// Realtime changes to [groupId] only (socket pushes, server to client).
  ///
  /// Refetch with [getGroup] when a change's version is newer than the local
  /// snapshot; a deleted change means the group closed.
  Stream<GroupChange> changes(String groupId);

  /// Promotes the current user to host of [groupId].
  Future<Result<Group, AppFailure>> becomeHost(String groupId);

  /// Sets the public meeting point for [groupId].
  Future<Result<Group, AppFailure>> setMeetingPoint(
    String groupId, {
    required String label,
    String? note,
  });

  /// Replaces the caller's item list (and optional share override) in
  /// [groupId].
  Future<Result<Group, AppFailure>> setMyItems(
    String groupId, {
    required List<GroupItem> items,
    int? shareInr,
  });

  /// Marks the caller's payment as UPI sent or cash proposed.
  Future<Result<Group, AppFailure>> markPayment(
    String groupId, {
    required GroupPaymentMethod method,
  });

  /// Host confirms a joiner's payment (`sent` → `confirmed`,
  /// `cashProposed` → `cashAgreed`).
  Future<Result<Group, AppFailure>> confirmPayment(
    String groupId, {
    required String userId,
  });

  /// Host rejects a joiner's payment back to `pending`.
  Future<Result<Group, AppFailure>> rejectPayment(
    String groupId, {
    required String userId,
  });

  /// Host sends a payment reminder push to [userId].
  Future<Result<void, AppFailure>> remindPayment(
    String groupId, {
    required String userId,
  });

  /// Host flags [userId]'s item as unavailable before ordering.
  Future<Result<Group, AppFailure>> markItemUnavailable(
    String groupId, {
    required String userId,
  });

  /// Host marks the order as placed on the delivery platform.
  Future<Result<Group, AppFailure>> markOrderPlaced(String groupId);

  /// Marks the caller's items as received.
  Future<Result<Group, AppFailure>> markReceived(String groupId);

  /// Leaves [groupId] (allowed only before the order is placed).
  Future<Result<Group, AppFailure>> leave(String groupId);

  /// Closes a hostless group (`hostNeeded`) as `host_left`.
  Future<Result<void, AppFailure>> close(String groupId);

  /// Re-posts an intent for [groupId] to find more members.
  Future<Result<LiveIntent, AppFailure>> findMore(
    String groupId, {
    required double lat,
    required double lng,
    String? landmark,
  });
}

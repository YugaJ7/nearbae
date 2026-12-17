// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';

part 'join_request.freezed.dart';

/// Lifecycle status of a join request.
enum RequestStatus {
  /// Waiting for the receiver to accept or decline.
  pending,

  /// Accepted; group created or joined.
  accepted,

  /// Declined by the receiver.
  declined,

  /// Timed out after 60 seconds.
  expired,

  /// Withdrawn by the sender or cancelled by the system.
  cancelled,
}

/// Reason a request was cancelled.
enum RequestCancelReason {
  /// Sender tapped Cancel.
  senderCancelled,

  /// Either intent ended before response.
  intentEnded,

  /// One of the parties joined another group.
  groupJoined,

  /// Target's open group reached max capacity.
  groupFull,

  /// One party blocked the other.
  blocked,

  /// Account was suspended or deleted.
  accountClosed,

  /// Unrecognized server reason.
  unknown,
}

/// Direction filter for listing requests.
enum RequestDirection {
  /// Requests sent to the current user.
  incoming,

  /// Requests sent by the current user.
  outgoing,
}

/// Public profile summary of a request participant.
@freezed
abstract class RequestUser with _$RequestUser {
  /// Creates a [RequestUser].
  const factory RequestUser({
    required String id,
    required String name,
    required int ratingUp,
    required int ratingDown,
    AvatarColorId? avatarColor,
    String? verifiedCircleName,
  }) = _RequestUser;
}

/// A 60-second join request between two nearby users.
@freezed
abstract class JoinRequest with _$JoinRequest {
  /// Creates a [JoinRequest].
  const factory JoinRequest({
    required String id,
    required RequestUser from,
    required RequestUser to,
    required IntentMode fromMode,
    required DeliveryPlatform platform,
    required IntentMode toMode,
    required int amountInr,
    required int distanceM,
    required RequestStatus status,
    required DateTime expiresAt,
    required DateTime createdAt,
    int? cartBeforeInr,
    int? cartAfterInr,
    int? overFreeDeliveryInr,
    String? groupId,
    RequestCancelReason? cancelReason,
    @Default(Duration.zero) Duration clockSkew,
  }) = _JoinRequest;
}

/// Result of accepting an incoming request.
@freezed
abstract class RequestAcceptance with _$RequestAcceptance {
  /// Creates a [RequestAcceptance].
  const factory RequestAcceptance({
    required JoinRequest request,
    required String groupId,
  }) = _RequestAcceptance;
}

/// Domain projection of a realtime `request.updated` event.
@freezed
abstract class RequestUpdate with _$RequestUpdate {
  /// Creates a [RequestUpdate].
  const factory RequestUpdate({
    required String requestId,
    required RequestStatus status,
    required String counterpartName,
    RequestCancelReason? cancelReason,
    String? groupId,
  }) = _RequestUpdate;
}

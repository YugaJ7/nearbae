import 'package:nearbae/features/intent/data/intent_mapper.dart';
import 'package:nearbae/features/requests/domain/join_request.dart';
import 'package:nearbae/features/session/data/session_mapper.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

/// Maps [RequestDirection] to API [api.ListRequestsDirection].
extension RequestDirectionMapper on RequestDirection {
  api.ListRequestsDirection toApi() => switch (this) {
    RequestDirection.incoming => api.ListRequestsDirection.in2,
    RequestDirection.outgoing => api.ListRequestsDirection.out,
  };
}

/// Maps [api.PublicUser] to domain [RequestUser].
extension ApiPublicUserToRequestUser on api.PublicUser {
  RequestUser toRequestUser() => RequestUser(
    id: id.value,
    name: name,
    ratingUp: ratingUp,
    ratingDown: ratingDown,
    avatarColor: avatar.toDomainColor(),
    verifiedCircleName: verifiedCircleName,
  );
}

/// Maps [api.RequestStatus] to domain [RequestStatus].
extension ApiRequestStatusMapper on api.RequestStatus {
  RequestStatus toDomain() => switch (this) {
    api.RequestStatusKnown(:final value) => switch (value) {
      api.RequestStatusValue.pending => RequestStatus.pending,
      api.RequestStatusValue.accepted => RequestStatus.accepted,
      api.RequestStatusValue.declined => RequestStatus.declined,
      api.RequestStatusValue.expired => RequestStatus.expired,
      api.RequestStatusValue.cancelled => RequestStatus.cancelled,
    },
    api.RequestStatusUnknown() => RequestStatus.expired,
  };
}

/// Maps [api.RequestCancelReason] to domain [RequestCancelReason].
extension ApiRequestCancelReasonMapper on api.RequestCancelReason {
  RequestCancelReason toDomain() => switch (this) {
    api.RequestCancelReasonKnown(:final value) => switch (value) {
      api.RequestCancelReasonValue.senderCancelled =>
        RequestCancelReason.senderCancelled,
      api.RequestCancelReasonValue.intentEnded =>
        RequestCancelReason.intentEnded,
      api.RequestCancelReasonValue.groupJoined =>
        RequestCancelReason.groupJoined,
      api.RequestCancelReasonValue.groupFull => RequestCancelReason.groupFull,
      api.RequestCancelReasonValue.blocked => RequestCancelReason.blocked,
      api.RequestCancelReasonValue.accountClosed =>
        RequestCancelReason.accountClosed,
    },
    api.RequestCancelReasonUnknown() => RequestCancelReason.unknown,
  };
}

/// Maps [api.Request] to domain [JoinRequest].
extension ApiRequestMapper on api.Request {
  JoinRequest toDomain({Duration clockSkew = Duration.zero}) => JoinRequest(
    id: id.value,
    from: from.toRequestUser(),
    to: to.toRequestUser(),
    fromMode: fromMode.toDomain(),
    toMode: toMode.toDomain(),
    platform: platform.toDomain(),
    amountInr: amountInr,
    distanceM: distanceM,
    cartBeforeInr: cartBeforeInr,
    cartAfterInr: cartAfterInr,
    overFreeDeliveryInr: overFreeDeliveryInr,
    groupId: groupId?.value,
    status: status.toDomain(),
    cancelReason: cancelReason?.toDomain(),
    expiresAt: expiresAt,
    createdAt: createdAt,
    clockSkew: clockSkew,
  );
}

/// Maps [api.RequestAccepted] to domain [RequestAcceptance].
extension ApiRequestAcceptedMapper on api.RequestAccepted {
  RequestAcceptance toDomain() =>
      RequestAcceptance(request: request.toDomain(), groupId: group.id.value);
}

/// Maps a realtime `request.incoming` event to a domain [JoinRequest].
extension RtRequestIncomingMapper on api.RtRequestIncomingEvent {
  JoinRequest toDomain({
    required RequestUser receiver,
    required DateTime localReceivedAt,
  }) {
    final skew = sentAt.difference(localReceivedAt);
    return JoinRequest(
      id: data.requestId.value,
      from: data.from.toRequestUser(),
      to: receiver,
      fromMode: data.fromMode.toDomain(),
      toMode: data.toMode.toDomain(),
      platform: data.platform.toDomain(),
      amountInr: data.amountInr,
      distanceM: data.distanceM,
      cartBeforeInr: data.cartBeforeInr,
      cartAfterInr: data.cartAfterInr,
      overFreeDeliveryInr: data.overFreeDeliveryInr,
      groupId: data.groupId?.value,
      status: RequestStatus.pending,
      expiresAt: data.expiresAt,
      createdAt: sentAt,
      clockSkew: skew,
    );
  }
}

/// Maps [api.RtRequestUpdatedStatus] to domain [RequestStatus].
extension RtRequestUpdatedStatusMapper on api.RtRequestUpdatedStatus {
  RequestStatus toDomain() => switch (this) {
    api.RtRequestUpdatedStatusKnown(:final value) => switch (value) {
      api.RtRequestUpdatedStatusValue.accepted => RequestStatus.accepted,
      api.RtRequestUpdatedStatusValue.declined => RequestStatus.declined,
      api.RtRequestUpdatedStatusValue.expired => RequestStatus.expired,
      api.RtRequestUpdatedStatusValue.cancelled => RequestStatus.cancelled,
    },
    api.RtRequestUpdatedStatusUnknown() => RequestStatus.expired,
  };
}

/// Maps [api.RtRequestUpdated] to domain [RequestUpdate].
extension RtRequestUpdatedMapper on api.RtRequestUpdated {
  RequestUpdate toDomain() => RequestUpdate(
    requestId: requestId.value,
    status: status.toDomain(),
    counterpartName: counterpart.name,
    cancelReason: cancelReason?.toDomain(),
    groupId: groupId?.value,
  );
}

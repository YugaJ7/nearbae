import 'package:nearbae/features/group/domain/chat_message.dart';
import 'package:nearbae/features/group/domain/group.dart';
import 'package:nearbae/features/group/domain/group_change.dart';
import 'package:nearbae/features/intent/data/intent_mapper.dart';
import 'package:nearbae/features/session/data/session_mapper.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

/// Maps [api.GroupStatus] to domain [GroupStatus].
extension ApiGroupStatusMapper on api.GroupStatus {
  GroupStatus toDomain() => switch (this) {
    api.GroupStatusKnown(:final value) => switch (value) {
      api.GroupStatusValue.hostNeeded => GroupStatus.hostNeeded,
      api.GroupStatusValue.open => GroupStatus.open,
      api.GroupStatusValue.ordered => GroupStatus.ordered,
      api.GroupStatusValue.closed => GroupStatus.closed,
    },
    api.GroupStatusUnknown() => GroupStatus.closed,
  };
}

/// Maps [api.GroupCloseReason] to domain [GroupCloseReason], or `null` for a
/// reason this build does not know.
extension ApiGroupCloseReasonMapper on api.GroupCloseReason {
  GroupCloseReason? toDomain() => switch (this) {
    api.GroupCloseReasonKnown(:final value) => switch (value) {
      api.GroupCloseReasonValue.completed => GroupCloseReason.completed,
      api.GroupCloseReasonValue.hostLeft => GroupCloseReason.hostLeft,
      api.GroupCloseReasonValue.notEnoughMembers =>
        GroupCloseReason.notEnoughMembers,
      api.GroupCloseReasonValue.adminClosed => GroupCloseReason.adminClosed,
    },
    api.GroupCloseReasonUnknown() => null,
  };
}

/// Maps a realtime `group.updated` payload to a domain [GroupChange].
extension ApiRtGroupUpdatedMapper on api.RtGroupUpdated {
  GroupChange toDomain() => GroupChange(
    groupId: groupId.value,
    version: version,
    deleted: deleted ?? false,
    closeReason: group.closeReason?.toDomain(),
    ratingPromptId: ratingPromptId?.value,
  );
}

/// Maps [api.MemberRole] to domain [GroupMemberRole].
extension ApiMemberRoleMapper on api.MemberRole {
  GroupMemberRole toDomain() => switch (this) {
    api.MemberRoleKnown(:final value) => switch (value) {
      api.MemberRoleValue.host => GroupMemberRole.host,
      api.MemberRoleValue.joiner => GroupMemberRole.joiner,
    },
    api.MemberRoleUnknown() => GroupMemberRole.joiner,
  };
}

/// Maps [api.MemberState] to an active boolean.
extension ApiMemberStateMapper on api.MemberState {
  bool get isActive => switch (this) {
    api.MemberStateKnown(:final value) => value == api.MemberStateValue.active,
    api.MemberStateUnknown() => false,
  };
}

/// Maps [api.PaymentStatus] to domain [MemberPaymentStatus].
extension ApiPaymentStatusMapper on api.PaymentStatus {
  MemberPaymentStatus toDomain() => switch (this) {
    api.PaymentStatusKnown(:final value) => switch (value) {
      api.PaymentStatusValue.notApplicable => MemberPaymentStatus.notApplicable,
      api.PaymentStatusValue.pending => MemberPaymentStatus.pending,
      api.PaymentStatusValue.sent => MemberPaymentStatus.sent,
      api.PaymentStatusValue.confirmed => MemberPaymentStatus.confirmed,
      api.PaymentStatusValue.cashProposed => MemberPaymentStatus.cashProposed,
      api.PaymentStatusValue.cashAgreed => MemberPaymentStatus.cashAgreed,
    },
    api.PaymentStatusUnknown() => MemberPaymentStatus.pending,
  };
}

/// Maps [api.PaymentMethod] to domain [GroupPaymentMethod], or `null` when
/// unknown.
extension ApiPaymentMethodMapper on api.PaymentMethod {
  GroupPaymentMethod? toDomain() => switch (this) {
    api.PaymentMethodKnown(:final value) => switch (value) {
      api.PaymentMethodValue.upi => GroupPaymentMethod.upi,
      api.PaymentMethodValue.cash => GroupPaymentMethod.cash,
    },
    api.PaymentMethodUnknown() => null,
  };
}

/// Maps domain [GroupPaymentMethod] to [api.PaymentMethod].
extension GroupPaymentMethodApiMapper on GroupPaymentMethod {
  api.PaymentMethod toApi() => switch (this) {
    GroupPaymentMethod.upi => api.PaymentMethod.upi,
    GroupPaymentMethod.cash => api.PaymentMethod.cash,
  };
}

/// Maps [api.MemberPayment] to domain [MemberPayment].
extension ApiMemberPaymentMapper on api.MemberPayment {
  MemberPayment toDomain() =>
      MemberPayment(status: status.toDomain(), method: method?.toDomain());
}

/// Maps [api.GroupItem] to domain [GroupItem].
extension ApiGroupItemMapper on api.GroupItem {
  GroupItem toDomain() =>
      GroupItem(name: name, quantity: quantity, amountInr: amountInr?.value);
}

/// Maps domain [GroupItem] to [api.GroupItem].
extension GroupItemApiMapper on GroupItem {
  api.GroupItem toApi() => api.GroupItem(
    name: name,
    quantity: quantity,
    amountInr: amountInr == null ? null : api.Inr(amountInr!),
  );
}

/// Maps [api.MeetingPoint] to domain [MeetingPoint].
extension ApiMeetingPointMapper on api.MeetingPoint {
  MeetingPoint toDomain() => MeetingPoint(label: label, note: note);
}

/// Maps [api.GroupMember] to domain [GroupMember].
extension ApiGroupMemberMapper on api.GroupMember {
  GroupMember toDomain() => GroupMember(
    userId: user.id.value,
    firstName: user.name,
    avatar: user.avatar.toDomainColor(),
    ratingUp: user.ratingUp,
    ratingDown: user.ratingDown,
    role: role.toDomain(),
    active: state.isActive,
    items: [for (final item in items) item.toDomain()],
    shareInr: shareInr.value,
    cartValueInr: cartValueInr.value,
    gapInr: gapInr.value,
    payment: payment.toDomain(),
    itemUnavailable: itemUnavailable,
    receivedAt: receivedAt,
  );
}

/// Maps [api.Group] to domain [Group].
extension ApiGroupMapper on api.Group {
  Group toDomain() => Group(
    id: id.value,
    version: version,
    platform: platform.toDomain(),
    status: status.toDomain(),
    hostId: hostId?.value,
    hostUpiId: hostUpiId,
    members: [for (final member in members) member.toDomain()],
    meetingPoint: meetingPoint?.toDomain(),
    freeDeliveryThresholdInr: freeDeliveryThresholdInr,
    totalInr: totalInr?.value,
    cartValueInr: cartValueInr.value,
    remainingGapInr: remainingGapInr.value,
    hostNeededSince: hostNeededSince,
    orderPlacedAt: orderPlacedAt,
  );
}

/// Maps [api.MessageType] to domain [ChatMessageType].
extension ApiMessageTypeMapper on api.MessageType {
  ChatMessageType toDomain() => switch (this) {
    api.MessageTypeKnown(:final value) => switch (value) {
      api.MessageTypeValue.text => ChatMessageType.text,
      api.MessageTypeValue.system => ChatMessageType.system,
    },
    api.MessageTypeUnknown() => ChatMessageType.system,
  };
}

/// Maps [api.Message] to domain [ChatMessage].
extension ApiMessageMapper on api.Message {
  ChatMessage toDomain() => ChatMessage(
    id: id.value,
    clientMessageId: clientMessageId,
    senderId: senderId?.value,
    type: type.toDomain(),
    body: body ?? systemCode ?? '',
    systemCode: systemCode,
    params: params ?? const <String, Object?>{},
    createdAt: createdAt,
  );
}

/// Maps [api.MessagePage] to domain [ChatMessagePage].
extension ApiMessagePageMapper on api.MessagePage {
  ChatMessagePage toDomain() => ChatMessagePage(
    items: [for (final item in items) item.toDomain()],
    nextBefore: nextBefore?.value,
  );
}

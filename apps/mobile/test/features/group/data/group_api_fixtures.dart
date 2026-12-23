import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

/// An API group snapshot with a single host member.
api.Group apiGroupFixture({
  String id = 'grp-1',
  int version = 2,
  api.GroupStatus status = api.GroupStatus.open,
  api.GroupCloseReason? closeReason,
}) => api.Group(
  id: api.ObjectId(id),
  version: version,
  origin: api.GroupOrigin.match,
  platform: api.Platform.blinkit,
  status: status,
  closeReason: closeReason,
  hostId: const api.ObjectId('u1'),
  hostUpiId: 'host@upi',
  members: [
    const api.GroupMember(
      user: api.PublicUser(
        id: api.ObjectId('u1'),
        name: 'Riya',
        avatar: api.Avatar(type: api.AvatarType.initial, value: 'teal'),
        ratingUp: 4,
        ratingDown: 0,
        verifiedCircleName: null,
      ),
      role: api.MemberRole.host,
      state: api.MemberState.active,
      items: [],
      cartValueInr: api.Inr(120),
      gapInr: api.Inr(79),
      shareInr: api.Inr(120),
      payment: api.MemberPayment(status: api.PaymentStatus.notApplicable),
      itemUnavailable: false,
      receivedAt: null,
    ),
  ],
  meetingPoint: null,
  cartValueInr: const api.Inr(120),
  remainingGapInr: const api.Inr(79),
  hostNeededSince: null,
  orderPlacedAt: null,
  closedAt: null,
);

/// A realtime `group.updated` payload for [groupId] at [version].
///
/// A [deleted] payload carries the closed snapshot with [closeReason].
api.RtGroupUpdated rtGroupUpdatedFixture({
  required String groupId,
  required int version,
  bool? deleted,
  api.GroupCloseReason? closeReason,
  String? ratingPromptId,
}) => api.RtGroupUpdated(
  groupId: api.ObjectId(groupId),
  version: version,
  change: api.RtGroupUpdatedChange(
    kind: deleted ?? false
        ? api.RtGroupChangeKind.closed
        : api.RtGroupChangeKind.paymentUpdated,
    actorId: null,
    subjectUserId: null,
  ),
  group: apiGroupFixture(
    id: groupId,
    version: version,
    status: deleted ?? false ? api.GroupStatus.closed : api.GroupStatus.open,
    closeReason: closeReason,
  ),
  deleted: deleted,
  ratingPromptId: ratingPromptId == null ? null : api.ObjectId(ratingPromptId),
);

/// [rtGroupUpdatedFixture] wrapped in its Socket.IO envelope.
api.RtGroupUpdatedEvent rtGroupUpdatedEventFixture({
  required String groupId,
  required int version,
  bool? deleted,
  api.GroupCloseReason? closeReason,
  String? ratingPromptId,
}) => api.RtGroupUpdatedEvent(
  eventId: 'evt-$groupId-$version',
  v: api.RtEnvelopeV.field1,
  sentAt: DateTime.utc(2026, 12, 18, 12),
  data: rtGroupUpdatedFixture(
    groupId: groupId,
    version: version,
    deleted: deleted,
    closeReason: closeReason,
    ratingPromptId: ratingPromptId,
  ),
);

import 'package:nearbae/features/group/domain/group.dart';
import 'package:nearbae/features/intent/domain/intent.dart';

/// Host user id used by group presentation tests.
const String hostId = 'host-1';

/// First joiner user id used by group presentation tests.
const String joinerId = 'joiner-1';

/// Second joiner user id used by group presentation tests.
const String joiner2Id = 'joiner-2';

/// Builds a [GroupMember] with sensible defaults.
GroupMember memberFixture({
  String userId = joinerId,
  String firstName = 'Aman',
  GroupMemberRole role = GroupMemberRole.joiner,
  bool active = true,
  List<GroupItem> items = const [
    GroupItem(name: 'Cold coffee', quantity: 1, amountInr: 58),
  ],
  int shareInr = 58,
  MemberPaymentStatus payment = MemberPaymentStatus.pending,
  GroupPaymentMethod? method,
  bool itemUnavailable = false,
  DateTime? receivedAt,
}) => GroupMember(
  userId: userId,
  firstName: firstName,
  ratingUp: 0,
  ratingDown: 0,
  role: role,
  active: active,
  items: items,
  shareInr: shareInr,
  cartValueInr: 120,
  gapInr: 80,
  payment: MemberPayment(status: payment, method: method),
  itemUnavailable: itemUnavailable,
  receivedAt: receivedAt,
);

/// Host member (payment not applicable).
GroupMember hostFixture({
  List<GroupItem> items = const [
    GroupItem(name: 'Chips', quantity: 2, amountInr: 40),
  ],
  int shareInr = 160,
  DateTime? receivedAt,
}) => memberFixture(
  userId: hostId,
  firstName: 'Riya',
  role: GroupMemberRole.host,
  items: items,
  shareInr: shareInr,
  payment: MemberPaymentStatus.notApplicable,
  receivedAt: receivedAt,
);

/// Builds a [Group] with a host and one joiner by default.
Group groupFixture({
  GroupStatus status = GroupStatus.open,
  List<GroupMember>? members,
  String? hostIdOverride = hostId,
  String? hostUpiId = 'riya@upi',
  MeetingPoint? meetingPoint,
  DateTime? hostNeededSince,
  int version = 3,
}) => Group(
  id: 'grp-1',
  version: version,
  platform: DeliveryPlatform.blinkit,
  status: status,
  members: members ?? [hostFixture(), memberFixture()],
  cartValueInr: 218,
  remainingGapInr: 0,
  hostId: hostIdOverride,
  hostUpiId: hostUpiId,
  meetingPoint: meetingPoint,
  hostNeededSince: hostNeededSince,
);

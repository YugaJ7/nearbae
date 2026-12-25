import 'package:nearbae/features/group/domain/group.dart';

/// Most active members a group can hold (SPEC §13 Group rules).
const int maxGroupMembers = 4;

/// A hostless group closes this long after `hostNeededSince` (ADR 0034 #8).
const Duration hostDropoutWindow = Duration(minutes: 10);

/// Whole minutes (at least 1) until a hostless group closes.
int hostDropoutMinutesLeft(Group group, DateTime now) {
  final since = group.hostNeededSince;
  if (since == null) return hostDropoutWindow.inMinutes;
  final left = since.add(hostDropoutWindow).difference(now);
  final minutes = (left.inSeconds / Duration.secondsPerMinute).ceil();
  return minutes < 1 ? 1 : minutes;
}

/// Status stepper position: 0 Host, 1 Paid, 2 Ordered, 3 Received.
int groupStepIndex(Group group, GroupMember? me) => switch (group.status) {
  GroupStatus.hostNeeded => 0,
  GroupStatus.open => _hasJoiners(group) && group.allSettled ? 1 : 0,
  GroupStatus.ordered => me?.receivedAt == null ? 2 : 3,
  GroupStatus.closed => 3,
};

/// Badge shown next to a member's share in the order split.
enum PaymentBadgeKind {
  host,
  unpaid,
  sent,
  paid,
  cashPending,
  cash,
  outOfStock,
}

/// The [PaymentBadgeKind] for [member].
PaymentBadgeKind paymentBadgeOf(GroupMember member) {
  if (member.role == GroupMemberRole.host) return PaymentBadgeKind.host;
  if (member.itemUnavailable) return PaymentBadgeKind.outOfStock;
  return switch (member.payment.status) {
    MemberPaymentStatus.notApplicable ||
    MemberPaymentStatus.pending => PaymentBadgeKind.unpaid,
    MemberPaymentStatus.sent => PaymentBadgeKind.sent,
    MemberPaymentStatus.confirmed => PaymentBadgeKind.paid,
    MemberPaymentStatus.cashProposed => PaymentBadgeKind.cashPending,
    MemberPaymentStatus.cashAgreed => PaymentBadgeKind.cash,
  };
}

/// Main action offered to the current user in the bottom bar.
enum GroupPrimaryAction {
  /// `host_needed`: anyone can claim the host role.
  becomeHost,

  /// Joiner without items (or without a share) must add items before paying.
  addItems,

  /// Joiner with a pending payment.
  pay,

  /// Joiner paid (UPI sent or cash proposed); the host must confirm.
  awaitingHost,

  /// Joiner's payment is confirmed or cash is agreed.
  settled,

  /// Host in `open`: open the platform app and mark the order placed.
  placeOrder,

  /// `ordered` and the current user has not marked received.
  markReceived,

  /// `ordered`, the current user received, others still have to.
  waitingForOthers,

  /// No action (not a member, inactive, or closed).
  none,
}

/// The [GroupPrimaryAction] for [me] in [group].
GroupPrimaryAction primaryActionFor(Group group, GroupMember? me) {
  if (me == null || !me.active) return GroupPrimaryAction.none;
  switch (group.status) {
    case GroupStatus.hostNeeded:
      return GroupPrimaryAction.becomeHost;
    case GroupStatus.closed:
      return GroupPrimaryAction.none;
    case GroupStatus.ordered:
      return me.receivedAt == null
          ? GroupPrimaryAction.markReceived
          : GroupPrimaryAction.waitingForOthers;
    case GroupStatus.open:
      if (me.role == GroupMemberRole.host) return GroupPrimaryAction.placeOrder;
      return switch (me.payment.status) {
        MemberPaymentStatus.sent ||
        MemberPaymentStatus.cashProposed => GroupPrimaryAction.awaitingHost,
        MemberPaymentStatus.confirmed ||
        MemberPaymentStatus.cashAgreed => GroupPrimaryAction.settled,
        MemberPaymentStatus.notApplicable || MemberPaymentStatus.pending =>
          me.items.isEmpty || me.shareInr < 1 || me.itemUnavailable
              ? GroupPrimaryAction.addItems
              : GroupPrimaryAction.pay,
      };
  }
}

/// Whether the host can mark the order placed (mirrors the server's
/// `assertReadyToOrder`: joiners exist, every joiner has items, no unresolved
/// out-of-stock item, every payment settled).
bool isReadyToOrder(Group group) {
  final joiners = _activeJoiners(group);
  return joiners.isNotEmpty &&
      joiners.every(
        (m) => m.items.isNotEmpty && !m.itemUnavailable && m.payment.isSettled,
      );
}

/// Number of active members who still have to mark received.
int pendingReceivers(Group group) =>
    group.activeMembers.where((m) => m.receivedAt == null).length;

/// Host action on one joiner's row.
enum HostMemberAction {
  confirmPayment,
  rejectPayment,
  agreeCash,
  rejectCash,
  remind,
  markOutOfStock,
}

/// Actions the host [meId] may take on [member] in [group].
List<HostMemberAction> hostActionsFor(
  Group group,
  GroupMember member,
  String meId,
) {
  if (!group.isHost(meId) ||
      group.status != GroupStatus.open ||
      member.role != GroupMemberRole.joiner ||
      !member.active) {
    return const [];
  }
  return [
    ...switch (member.payment.status) {
      MemberPaymentStatus.sent => const [
        HostMemberAction.confirmPayment,
        HostMemberAction.rejectPayment,
      ],
      MemberPaymentStatus.cashProposed => const [
        HostMemberAction.agreeCash,
        HostMemberAction.rejectCash,
      ],
      MemberPaymentStatus.notApplicable ||
      MemberPaymentStatus.pending => const [HostMemberAction.remind],
      MemberPaymentStatus.confirmed ||
      MemberPaymentStatus.cashAgreed => const <HostMemberAction>[],
    },
    if (member.items.isNotEmpty && !member.itemUnavailable)
      HostMemberAction.markOutOfStock,
  ];
}

/// Joiners whose payment the host must confirm or agree to, in member order.
List<GroupMember> paymentsAwaitingHost(Group group, String meId) {
  if (!group.isHost(meId) || group.status != GroupStatus.open) return const [];
  return [
    for (final member in _activeJoiners(group))
      if (member.payment.status == MemberPaymentStatus.sent ||
          member.payment.status == MemberPaymentStatus.cashProposed)
        member,
  ];
}

/// Entries of the group overflow menu.
enum GroupMenuAction { findMore, report, leave, close }

/// Everyone else who is or was in [group], once each: someone who left may be
/// exactly the person to report.
List<GroupMember> reportableMembers(Group group, String meId) {
  final seen = <String>{meId};
  return [
    for (final member in group.members)
      if (seen.add(member.userId)) member,
  ];
}

/// Menu entries available to [me] in [group].
List<GroupMenuAction> menuActionsFor(Group group, GroupMember? me) {
  if (me == null || !me.active) return const [];
  final canGrow =
      (group.status == GroupStatus.hostNeeded ||
          group.status == GroupStatus.open) &&
      group.activeMembers.length < maxGroupMembers;
  return [
    if (canGrow) GroupMenuAction.findMore,
    if (reportableMembers(group, me.userId).isNotEmpty) GroupMenuAction.report,
    if (group.status != GroupStatus.ordered) GroupMenuAction.leave,
    if (group.status == GroupStatus.hostNeeded) GroupMenuAction.close,
  ];
}

/// Whether [me] can edit their items (only before the order is placed).
bool canEditItems(Group group, GroupMember? me) =>
    me != null &&
    me.active &&
    (group.status == GroupStatus.open ||
        group.status == GroupStatus.hostNeeded);

bool _hasJoiners(Group group) => _activeJoiners(group).isNotEmpty;

List<GroupMember> _activeJoiners(Group group) => [
  for (final member in group.activeMembers)
    if (member.role == GroupMemberRole.joiner) member,
];

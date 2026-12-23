import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/features/group/domain/group.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';

GroupMember _member({
  required String userId,
  GroupMemberRole role = GroupMemberRole.joiner,
  bool active = true,
  MemberPaymentStatus paymentStatus = MemberPaymentStatus.pending,
  GroupPaymentMethod? paymentMethod,
  DateTime? receivedAt,
}) => GroupMember(
  userId: userId,
  firstName: 'User $userId',
  avatar: AvatarColorId.teal,
  ratingUp: 3,
  ratingDown: 0,
  role: role,
  active: active,
  items: const [GroupItem(name: 'Milk', quantity: 1, amountInr: 60)],
  shareInr: 60,
  cartValueInr: 60,
  gapInr: 139,
  payment: MemberPayment(status: paymentStatus, method: paymentMethod),
  itemUnavailable: false,
  receivedAt: receivedAt,
);

Group _group({
  String? hostId = 'u1',
  List<GroupMember>? members,
  GroupStatus status = GroupStatus.open,
}) => Group(
  id: 'grp-1',
  version: 1,
  platform: DeliveryPlatform.blinkit,
  status: status,
  hostId: hostId,
  hostUpiId: 'host@upi',
  members:
      members ??
      [
        _member(
          userId: 'u1',
          role: GroupMemberRole.host,
          paymentStatus: MemberPaymentStatus.notApplicable,
        ),
        _member(userId: 'u2', paymentStatus: MemberPaymentStatus.confirmed),
      ],
  cartValueInr: 120,
  remainingGapInr: 0,
);

void main() {
  group('Group helpers', () {
    test('me returns matching member or null', () {
      final group = _group();
      expect(group.me('u1')?.userId, 'u1');
      expect(group.me('u2')?.userId, 'u2');
      expect(group.me('missing'), isNull);
    });

    test('me prefers the active entry of someone who left and rejoined', () {
      final group = _group(
        members: [
          _member(userId: 'u2', active: false),
          _member(userId: 'u1', role: GroupMemberRole.host),
          _member(userId: 'u2'),
          _member(userId: 'u3', active: false),
        ],
      );
      expect(group.me('u2')?.active, isTrue);
      expect(group.me('u3')?.active, isFalse);
    });

    test('isHost returns true only when hostId matches userId', () {
      final group = _group();
      expect(group.isHost('u1'), isTrue);
      expect(group.isHost('u2'), isFalse);

      final hostless = _group(hostId: null, status: GroupStatus.hostNeeded);
      expect(hostless.isHost('u1'), isFalse);
    });

    test('activeMembers filters out inactive members', () {
      final group = _group(
        members: [
          _member(
            userId: 'u1',
            role: GroupMemberRole.host,
            paymentStatus: MemberPaymentStatus.notApplicable,
          ),
          _member(userId: 'u2', active: false),
          _member(userId: 'u3'),
        ],
      );
      expect(group.activeMembers.map((m) => m.userId), ['u1', 'u3']);
    });

    test('allSettled checks active joiners only', () {
      final settled = _group(
        members: [
          _member(
            userId: 'u1',
            role: GroupMemberRole.host,
            paymentStatus: MemberPaymentStatus.notApplicable,
          ),
          _member(
            userId: 'u2',
            paymentStatus: MemberPaymentStatus.confirmed,
            paymentMethod: GroupPaymentMethod.upi,
          ),
          _member(
            userId: 'u3',
            paymentStatus: MemberPaymentStatus.cashAgreed,
            paymentMethod: GroupPaymentMethod.cash,
          ),
          _member(userId: 'u4', active: false),
        ],
      );
      expect(settled.allSettled, isTrue);

      for (final unsettledStatus in [
        MemberPaymentStatus.pending,
        MemberPaymentStatus.sent,
        MemberPaymentStatus.cashProposed,
      ]) {
        final unsettled = _group(
          members: [
            _member(
              userId: 'u1',
              role: GroupMemberRole.host,
              paymentStatus: MemberPaymentStatus.notApplicable,
            ),
            _member(userId: 'u2', paymentStatus: unsettledStatus),
          ],
        );
        expect(unsettled.allSettled, isFalse);
      }
    });

    test('everyoneReceived requires all active members to have receivedAt', () {
      final now = DateTime.utc(2026, 12, 18, 12);
      final done = _group(
        status: GroupStatus.ordered,
        members: [
          _member(
            userId: 'u1',
            role: GroupMemberRole.host,
            paymentStatus: MemberPaymentStatus.notApplicable,
            receivedAt: now,
          ),
          _member(
            userId: 'u2',
            paymentStatus: MemberPaymentStatus.confirmed,
            receivedAt: now,
          ),
          _member(userId: 'u3', active: false),
        ],
      );
      expect(done.everyoneReceived, isTrue);

      final waiting = _group(
        status: GroupStatus.ordered,
        members: [
          _member(
            userId: 'u1',
            role: GroupMemberRole.host,
            paymentStatus: MemberPaymentStatus.notApplicable,
            receivedAt: now,
          ),
          _member(userId: 'u2', paymentStatus: MemberPaymentStatus.confirmed),
        ],
      );
      expect(waiting.everyoneReceived, isFalse);

      final empty = _group(members: const []);
      expect(empty.everyoneReceived, isFalse);
    });
  });

  group('MemberPayment', () {
    test('isSettled is true only for confirmed and cashAgreed', () {
      expect(
        const MemberPayment(status: MemberPaymentStatus.confirmed).isSettled,
        isTrue,
      );
      expect(
        const MemberPayment(status: MemberPaymentStatus.cashAgreed).isSettled,
        isTrue,
      );
      expect(
        const MemberPayment(status: MemberPaymentStatus.notApplicable)
            .isSettled,
        isFalse,
      );
      expect(
        const MemberPayment(status: MemberPaymentStatus.pending).isSettled,
        isFalse,
      );
      expect(
        const MemberPayment(status: MemberPaymentStatus.sent).isSettled,
        isFalse,
      );
      expect(
        const MemberPayment(status: MemberPaymentStatus.cashProposed).isSettled,
        isFalse,
      );
    });
  });
}

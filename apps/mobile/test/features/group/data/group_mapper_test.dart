import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/features/group/data/group_mapper.dart';
import 'package:nearbae/features/group/domain/chat_message.dart';
import 'package:nearbae/features/group/domain/group.dart';
import 'package:nearbae/features/group/domain/group_change.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

import 'group_api_fixtures.dart';

api.PublicUser _apiUser(String id, String name) => api.PublicUser(
  id: api.ObjectId(id),
  name: name,
  avatar: const api.Avatar(type: api.AvatarType.initial, value: 'blue'),
  ratingUp: 5,
  ratingDown: 1,
  verifiedCircleName: 'IIT Campus',
);

void main() {
  group('Group mappers', () {
    test('maps full api.Group and nested models to domain Group', () {
      final hostNeededSince = DateTime.utc(2026, 12, 18, 10);
      final orderPlacedAt = DateTime.utc(2026, 12, 18, 10, 15);
      final receivedAt = DateTime.utc(2026, 12, 18, 10, 30);

      final apiGroup = api.Group(
        id: const api.ObjectId('grp-1'),
        version: 4,
        origin: api.GroupOrigin.match,
        platform: api.Platform.zepto,
        status: api.GroupStatus.ordered,
        closeReason: null,
        hostId: const api.ObjectId('u1'),
        hostUpiId: 'riya@okaxis',
        members: [
          api.GroupMember(
            user: _apiUser('u1', 'Riya'),
            role: api.MemberRole.host,
            state: api.MemberState.active,
            items: const [
              api.GroupItem(name: 'Bread', quantity: 2, amountInr: api.Inr(80)),
              api.GroupItem(name: 'Butter', quantity: 1),
            ],
            cartValueInr: const api.Inr(120),
            gapInr: const api.Inr(79),
            shareInr: const api.Inr(120),
            payment: const api.MemberPayment(
              status: api.PaymentStatus.notApplicable,
            ),
            itemUnavailable: false,
            receivedAt: receivedAt,
          ),
          api.GroupMember(
            user: _apiUser('u2', 'Aman'),
            role: api.MemberRole.joiner,
            state: api.MemberState.left,
            items: const [],
            cartValueInr: const api.Inr(80),
            gapInr: const api.Inr(119),
            shareInr: const api.Inr(80),
            payment: const api.MemberPayment(
              status: api.PaymentStatus.cashAgreed,
              method: api.PaymentMethod.cash,
            ),
            itemUnavailable: true,
            receivedAt: null,
          ),
        ],
        meetingPoint: const api.MeetingPoint(
          label: 'Main Gate',
          note: 'Near security desk',
        ),
        freeDeliveryThresholdInr: 199,
        totalInr: const api.Inr(200),
        cartValueInr: const api.Inr(200),
        remainingGapInr: const api.Inr(0),
        hostNeededSince: hostNeededSince,
        orderPlacedAt: orderPlacedAt,
        closedAt: null,
      );

      final group = apiGroup.toDomain();

      expect(group.id, 'grp-1');
      expect(group.version, 4);
      expect(group.platform, DeliveryPlatform.zepto);
      expect(group.status, GroupStatus.ordered);
      expect(group.hostId, 'u1');
      expect(group.hostUpiId, 'riya@okaxis');
      expect(
        group.meetingPoint,
        const MeetingPoint(label: 'Main Gate', note: 'Near security desk'),
      );
      expect(group.freeDeliveryThresholdInr, 199);
      expect(group.totalInr, 200);
      expect(group.cartValueInr, 200);
      expect(group.remainingGapInr, 0);
      expect(group.hostNeededSince, hostNeededSince);
      expect(group.orderPlacedAt, orderPlacedAt);

      expect(group.members, hasLength(2));
      final host = group.members[0];
      expect(host.userId, 'u1');
      expect(host.firstName, 'Riya');
      expect(host.avatar, AvatarColorId.blue);
      expect(host.ratingUp, 5);
      expect(host.ratingDown, 1);
      expect(host.role, GroupMemberRole.host);
      expect(host.active, isTrue);
      expect(host.items, const [
        GroupItem(name: 'Bread', quantity: 2, amountInr: 80),
        GroupItem(name: 'Butter', quantity: 1),
      ]);
      expect(host.shareInr, 120);
      expect(host.cartValueInr, 120);
      expect(host.gapInr, 79);
      expect(
        host.payment,
        const MemberPayment(status: MemberPaymentStatus.notApplicable),
      );
      expect(host.itemUnavailable, isFalse);
      expect(host.receivedAt, receivedAt);

      final joiner = group.members[1];
      expect(joiner.role, GroupMemberRole.joiner);
      expect(joiner.active, isFalse);
      expect(
        joiner.payment,
        const MemberPayment(
          status: MemberPaymentStatus.cashAgreed,
          method: GroupPaymentMethod.cash,
        ),
      );
      expect(joiner.itemUnavailable, isTrue);
    });

    test('maps all GroupStatus values and unknown fallback to closed', () {
      expect(api.GroupStatus.hostNeeded.toDomain(), GroupStatus.hostNeeded);
      expect(api.GroupStatus.open.toDomain(), GroupStatus.open);
      expect(api.GroupStatus.ordered.toDomain(), GroupStatus.ordered);
      expect(api.GroupStatus.closed.toDomain(), GroupStatus.closed);
      expect(
        const api.GroupStatusUnknown('future_state').toDomain(),
        GroupStatus.closed,
      );
    });

    test(
      'maps unknown MemberRole, MemberState, PaymentStatus, PaymentMethod',
      () {
        expect(
          const api.MemberRoleUnknown('co_host').toDomain(),
          GroupMemberRole.joiner,
        );
        expect(const api.MemberStateUnknown('kicked').isActive, isFalse);
        expect(
          api.PaymentStatus.pending.toDomain(),
          MemberPaymentStatus.pending,
        );
        expect(api.PaymentStatus.sent.toDomain(), MemberPaymentStatus.sent);
        expect(
          api.PaymentStatus.confirmed.toDomain(),
          MemberPaymentStatus.confirmed,
        );
        expect(
          api.PaymentStatus.cashProposed.toDomain(),
          MemberPaymentStatus.cashProposed,
        );
        expect(
          const api.PaymentStatusUnknown('refunded').toDomain(),
          MemberPaymentStatus.pending,
        );
        expect(api.PaymentMethod.upi.toDomain(), GroupPaymentMethod.upi);
        expect(api.PaymentMethod.cash.toDomain(), GroupPaymentMethod.cash);
        expect(const api.PaymentMethodUnknown('card').toDomain(), isNull);
      },
    );

    test('maps domain GroupItem and GroupPaymentMethod to API models', () {
      const itemWithAmount = GroupItem(
        name: 'Milk',
        quantity: 2,
        amountInr: 120,
      );
      const itemWithoutAmount = GroupItem(name: 'Curd', quantity: 1);

      expect(
        itemWithAmount.toApi(),
        const api.GroupItem(name: 'Milk', quantity: 2, amountInr: api.Inr(120)),
      );
      expect(
        itemWithoutAmount.toApi(),
        const api.GroupItem(name: 'Curd', quantity: 1),
      );
      expect(GroupPaymentMethod.upi.toApi(), api.PaymentMethod.upi);
      expect(GroupPaymentMethod.cash.toApi(), api.PaymentMethod.cash);
    });
  });

  group('Group change mappers', () {
    test('maps every GroupCloseReason and an unknown reason to null', () {
      expect(
        api.GroupCloseReason.completed.toDomain(),
        GroupCloseReason.completed,
      );
      expect(
        api.GroupCloseReason.hostLeft.toDomain(),
        GroupCloseReason.hostLeft,
      );
      expect(
        api.GroupCloseReason.notEnoughMembers.toDomain(),
        GroupCloseReason.notEnoughMembers,
      );
      expect(
        api.GroupCloseReason.adminClosed.toDomain(),
        GroupCloseReason.adminClosed,
      );
      expect(const api.GroupCloseReasonUnknown('expired').toDomain(), isNull);
    });

    test('maps a version change: not deleted, no reason, no prompt', () {
      final change = rtGroupUpdatedFixture(
        groupId: 'grp-1',
        version: 5,
      ).toDomain();

      expect(change, const GroupChange(groupId: 'grp-1', version: 5));
      expect(change.deleted, isFalse);
    });

    test('maps a deleted change with close reason and rating prompt', () {
      final change = rtGroupUpdatedFixture(
        groupId: 'grp-1',
        version: 6,
        deleted: true,
        closeReason: api.GroupCloseReason.completed,
        ratingPromptId: 'prompt-1',
      ).toDomain();

      expect(
        change,
        const GroupChange(
          groupId: 'grp-1',
          version: 6,
          deleted: true,
          closeReason: GroupCloseReason.completed,
          ratingPromptId: 'prompt-1',
        ),
      );
    });

    test('maps a deleted change with an unknown reason to a null reason', () {
      final change = rtGroupUpdatedFixture(
        groupId: 'grp-1',
        version: 7,
        deleted: true,
        closeReason: const api.GroupCloseReasonUnknown('expired'),
      ).toDomain();

      expect(change.deleted, isTrue);
      expect(change.closeReason, isNull);
      expect(change.ratingPromptId, isNull);
    });
  });

  group('Chat message mappers', () {
    test('maps text message, system message, unknown type, and page', () {
      final createdAt = DateTime.utc(2026, 12, 18, 11);
      final page = api.MessagePage(
        items: [
          api.Message(
            id: const api.ObjectId('msg-1'),
            groupId: const api.ObjectId('grp-1'),
            senderId: const api.ObjectId('u1'),
            clientMessageId: 'cm-1',
            type: api.MessageType.text,
            body: 'On my way!',
            createdAt: createdAt,
          ),
          api.Message(
            id: const api.ObjectId('msg-2'),
            groupId: const api.ObjectId('grp-1'),
            clientMessageId: 'sys-2',
            type: api.MessageType.system,
            systemCode: 'payment_confirmed',
            params: const {'name': 'Aman'},
            createdAt: createdAt,
          ),
          api.Message(
            id: const api.ObjectId('msg-3'),
            groupId: const api.ObjectId('grp-1'),
            clientMessageId: 'sys-3',
            type: const api.MessageTypeUnknown('poll'),
            createdAt: createdAt,
          ),
        ],
        nextBefore: const api.Cursor('cursor-1'),
      );

      final mapped = page.toDomain();
      expect(mapped.nextBefore, 'cursor-1');
      expect(mapped.items, hasLength(3));

      expect(mapped.items[0].id, 'msg-1');
      expect(mapped.items[0].clientMessageId, 'cm-1');
      expect(mapped.items[0].senderId, 'u1');
      expect(mapped.items[0].type, ChatMessageType.text);
      expect(mapped.items[0].body, 'On my way!');
      expect(mapped.items[0].params, isEmpty);
      expect(mapped.items[0].delivery, ChatMessageDelivery.sent);

      expect(mapped.items[1].type, ChatMessageType.system);
      expect(mapped.items[1].senderId, isNull);
      expect(mapped.items[1].systemCode, 'payment_confirmed');
      expect(mapped.items[1].body, 'payment_confirmed');
      expect(mapped.items[1].params, {'name': 'Aman'});

      expect(mapped.items[2].type, ChatMessageType.system);
      expect(mapped.items[2].body, '');
    });
  });
}

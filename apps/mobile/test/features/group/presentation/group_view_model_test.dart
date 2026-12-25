import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/features/group/domain/group.dart';
import 'package:nearbae/features/group/presentation/group_view_model.dart';

import '../group_fixtures.dart';

void main() {
  group('groupStepIndex', () {
    test('host needed and unpaid open groups sit on Host', () {
      final hostless = groupFixture(
        status: GroupStatus.hostNeeded,
        hostIdOverride: null,
      );
      expect(groupStepIndex(hostless, null), 0);
      expect(groupStepIndex(groupFixture(), null), 0);
    });

    test('all joiners settled moves to Paid', () {
      final group = groupFixture(
        members: [
          hostFixture(),
          memberFixture(payment: MemberPaymentStatus.confirmed),
        ],
      );
      expect(groupStepIndex(group, null), 1);
    });

    test('ordered is Ordered until I received, then Received', () {
      final ordered = groupFixture(status: GroupStatus.ordered);
      expect(groupStepIndex(ordered, memberFixture()), 2);
      expect(
        groupStepIndex(ordered, memberFixture(receivedAt: DateTime(2026))),
        3,
      );
      expect(groupStepIndex(groupFixture(status: GroupStatus.closed), null), 3);
    });
  });

  test('paymentBadgeOf maps every payment status', () {
    expect(paymentBadgeOf(hostFixture()), PaymentBadgeKind.host);
    expect(
      paymentBadgeOf(memberFixture(itemUnavailable: true)),
      PaymentBadgeKind.outOfStock,
    );
    final cases = {
      MemberPaymentStatus.pending: PaymentBadgeKind.unpaid,
      MemberPaymentStatus.notApplicable: PaymentBadgeKind.unpaid,
      MemberPaymentStatus.sent: PaymentBadgeKind.sent,
      MemberPaymentStatus.confirmed: PaymentBadgeKind.paid,
      MemberPaymentStatus.cashProposed: PaymentBadgeKind.cashPending,
      MemberPaymentStatus.cashAgreed: PaymentBadgeKind.cash,
    };
    for (final MapEntry(:key, :value) in cases.entries) {
      expect(
        paymentBadgeOf(memberFixture(payment: key)),
        value,
        reason: '$key',
      );
    }
  });

  group('primaryActionFor', () {
    test('none for missing or inactive members and closed groups', () {
      expect(primaryActionFor(groupFixture(), null), GroupPrimaryAction.none);
      expect(
        primaryActionFor(groupFixture(), memberFixture(active: false)),
        GroupPrimaryAction.none,
      );
      expect(
        primaryActionFor(
          groupFixture(status: GroupStatus.closed),
          memberFixture(),
        ),
        GroupPrimaryAction.none,
      );
    });

    test('host needed offers becoming host', () {
      expect(
        primaryActionFor(
          groupFixture(status: GroupStatus.hostNeeded),
          memberFixture(),
        ),
        GroupPrimaryAction.becomeHost,
      );
    });

    test(
      'joiner without items, share or with an out-of-stock item adds items',
      () {
        final group = groupFixture();
        expect(
          primaryActionFor(group, memberFixture(items: const [])),
          GroupPrimaryAction.addItems,
        );
        expect(
          primaryActionFor(group, memberFixture(shareInr: 0)),
          GroupPrimaryAction.addItems,
        );
        expect(
          primaryActionFor(group, memberFixture(itemUnavailable: true)),
          GroupPrimaryAction.addItems,
        );
      },
    );

    test('joiner payment states map to pay, awaiting and settled', () {
      final group = groupFixture();
      expect(primaryActionFor(group, memberFixture()), GroupPrimaryAction.pay);
      for (final status in [
        MemberPaymentStatus.sent,
        MemberPaymentStatus.cashProposed,
      ]) {
        expect(
          primaryActionFor(group, memberFixture(payment: status)),
          GroupPrimaryAction.awaitingHost,
        );
      }
      for (final status in [
        MemberPaymentStatus.confirmed,
        MemberPaymentStatus.cashAgreed,
      ]) {
        expect(
          primaryActionFor(group, memberFixture(payment: status)),
          GroupPrimaryAction.settled,
        );
      }
    });

    test('host in open places the order', () {
      expect(
        primaryActionFor(groupFixture(), hostFixture()),
        GroupPrimaryAction.placeOrder,
      );
    });

    test('ordered: mark received, then wait for others', () {
      final ordered = groupFixture(status: GroupStatus.ordered);
      expect(
        primaryActionFor(ordered, memberFixture()),
        GroupPrimaryAction.markReceived,
      );
      expect(
        primaryActionFor(ordered, memberFixture(receivedAt: DateTime(2026))),
        GroupPrimaryAction.waitingForOthers,
      );
    });
  });

  group('isReadyToOrder', () {
    test('needs a joiner with items, no out-of-stock item and settled pay', () {
      expect(isReadyToOrder(groupFixture(members: [hostFixture()])), isFalse);
      expect(isReadyToOrder(groupFixture()), isFalse);
      expect(
        isReadyToOrder(
          groupFixture(
            members: [
              hostFixture(),
              memberFixture(
                payment: MemberPaymentStatus.confirmed,
                items: const [],
              ),
            ],
          ),
        ),
        isFalse,
      );
      expect(
        isReadyToOrder(
          groupFixture(
            members: [
              hostFixture(),
              memberFixture(
                payment: MemberPaymentStatus.cashAgreed,
                itemUnavailable: true,
              ),
            ],
          ),
        ),
        isFalse,
      );
      expect(
        isReadyToOrder(
          groupFixture(
            members: [
              hostFixture(),
              memberFixture(payment: MemberPaymentStatus.confirmed),
              memberFixture(
                userId: joiner2Id,
                payment: MemberPaymentStatus.cashAgreed,
              ),
              memberFixture(userId: 'gone', active: false),
            ],
          ),
        ),
        isTrue,
      );
    });
  });

  test('pendingReceivers counts active members without receivedAt', () {
    final group = groupFixture(
      status: GroupStatus.ordered,
      members: [
        hostFixture(receivedAt: DateTime(2026)),
        memberFixture(),
        memberFixture(userId: 'gone', active: false),
      ],
    );
    expect(pendingReceivers(group), 1);
  });

  group('hostActionsFor', () {
    test('only the host, in open, on active joiners', () {
      final group = groupFixture();
      expect(hostActionsFor(group, memberFixture(), joinerId), isEmpty);
      expect(hostActionsFor(group, hostFixture(), hostId), isEmpty);
      expect(
        hostActionsFor(
          groupFixture(status: GroupStatus.ordered),
          memberFixture(),
          hostId,
        ),
        isEmpty,
      );
      expect(
        hostActionsFor(group, memberFixture(active: false), hostId),
        isEmpty,
      );
    });

    test('actions follow the payment state', () {
      final group = groupFixture();
      expect(hostActionsFor(group, memberFixture(), hostId), [
        HostMemberAction.remind,
        HostMemberAction.markOutOfStock,
      ]);
      expect(
        hostActionsFor(
          group,
          memberFixture(payment: MemberPaymentStatus.sent),
          hostId,
        ),
        [
          HostMemberAction.confirmPayment,
          HostMemberAction.rejectPayment,
          HostMemberAction.markOutOfStock,
        ],
      );
      expect(
        hostActionsFor(
          group,
          memberFixture(
            payment: MemberPaymentStatus.cashProposed,
            items: const [],
          ),
          hostId,
        ),
        [HostMemberAction.agreeCash, HostMemberAction.rejectCash],
      );
      expect(
        hostActionsFor(
          group,
          memberFixture(
            payment: MemberPaymentStatus.confirmed,
            itemUnavailable: true,
          ),
          hostId,
        ),
        isEmpty,
      );
    });
  });

  test('paymentsAwaitingHost lists sent and cash-proposed joiners', () {
    final group = groupFixture(
      members: [
        hostFixture(),
        memberFixture(payment: MemberPaymentStatus.sent),
        memberFixture(
          userId: joiner2Id,
          payment: MemberPaymentStatus.cashProposed,
        ),
        memberFixture(userId: 'j3', payment: MemberPaymentStatus.confirmed),
      ],
    );
    expect(paymentsAwaitingHost(group, hostId).map((m) => m.userId), [
      joinerId,
      joiner2Id,
    ]);
    expect(paymentsAwaitingHost(group, joinerId), isEmpty);
    expect(
      paymentsAwaitingHost(groupFixture(status: GroupStatus.ordered), hostId),
      isEmpty,
    );
  });

  group('menuActionsFor', () {
    test('open group under 4: find more, report and leave', () {
      expect(menuActionsFor(groupFixture(), memberFixture()), [
        GroupMenuAction.findMore,
        GroupMenuAction.report,
        GroupMenuAction.leave,
      ]);
    });

    test('host needed adds close; full groups cannot find more', () {
      final full = groupFixture(
        status: GroupStatus.hostNeeded,
        members: [
          memberFixture(userId: 'a'),
          memberFixture(userId: 'b'),
          memberFixture(userId: 'c'),
          memberFixture(),
        ],
      );
      expect(menuActionsFor(full, memberFixture()), [
        GroupMenuAction.report,
        GroupMenuAction.leave,
        GroupMenuAction.close,
      ]);
    });

    test('ordered: only report; non-members: nothing', () {
      expect(
        menuActionsFor(
          groupFixture(status: GroupStatus.ordered),
          memberFixture(),
        ),
        [GroupMenuAction.report],
      );
      expect(menuActionsFor(groupFixture(), null), isEmpty);
    });

    test('nobody else in the group: nothing to report', () {
      final alone = groupFixture(members: [memberFixture()]);
      expect(
        menuActionsFor(alone, memberFixture()),
        isNot(contains(GroupMenuAction.report)),
      );
    });
  });

  test('reportableMembers lists others once, including those who left', () {
    final group = groupFixture(
      members: [
        hostFixture(),
        memberFixture(),
        memberFixture(userId: joiner2Id, active: false),
        memberFixture(userId: joiner2Id),
      ],
    );
    expect(reportableMembers(group, joinerId).map((member) => member.userId), [
      hostId,
      joiner2Id,
    ]);
  });

  test('canEditItems only before ordering for active members', () {
    expect(canEditItems(groupFixture(), memberFixture()), isTrue);
    expect(
      canEditItems(
        groupFixture(status: GroupStatus.hostNeeded),
        memberFixture(),
      ),
      isTrue,
    );
    expect(
      canEditItems(groupFixture(status: GroupStatus.ordered), memberFixture()),
      isFalse,
    );
    expect(canEditItems(groupFixture(), memberFixture(active: false)), isFalse);
    expect(canEditItems(groupFixture(), null), isFalse);
  });

  test('hostDropoutMinutesLeft rounds up and never goes below 1', () {
    final since = DateTime.utc(2026, 12, 22, 12);
    final group = groupFixture(
      status: GroupStatus.hostNeeded,
      hostNeededSince: since,
    );
    expect(hostDropoutMinutesLeft(group, since), 10);
    expect(
      hostDropoutMinutesLeft(
        group,
        since.add(const Duration(minutes: 3, seconds: 10)),
      ),
      7,
    );
    expect(
      hostDropoutMinutesLeft(group, since.add(const Duration(minutes: 30))),
      1,
    );
    expect(hostDropoutMinutesLeft(groupFixture(), since), 10);
  });
}

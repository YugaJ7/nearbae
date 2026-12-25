import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/group/domain/chat_message.dart';
import 'package:nearbae/features/group/domain/group.dart';

import '../../../../helpers/golden_app.dart';
import '../../group_fixtures.dart';
import 'group_page_harness.dart';

/// The group page for [userId] behind its own [GoRouter] (the page reads
/// `GoRouter.of` for back handling), fed by mocked repositories.
Widget _groupScreen({
  required String userId,
  required Group group,
  List<ChatMessage> messages = const [],
}) {
  final harness = GroupPageHarness(
    currentUserId: userId,
    initial: Ok(group),
    messages: messages,
  );
  addTearDown(harness.dispose);
  final router = GoRouter(
    initialLocation: '/groups/${GroupPageHarness.groupId}',
    routes: [
      GoRoute(path: '/groups/:groupId', builder: (_, _) => harness.page()),
    ],
  );
  addTearDown(router.dispose);
  return Router.withConfig(config: router);
}

/// Chat after ordering, newest first: the host's "order placed" system line
/// and the joiner's own reply (outgoing bubbles carry no clock time, so the
/// golden does not depend on the machine's time zone).
List<ChatMessage> _handoverChat() => [
  ChatMessage(
    id: 'msg-2',
    type: ChatMessageType.text,
    body: 'On my way',
    createdAt: groupTestNow.add(const Duration(minutes: 2)),
    clientMessageId: 'client-2',
    senderId: joinerId,
  ),
  ChatMessage(
    id: 'msg-1',
    type: ChatMessageType.system,
    body: '',
    createdAt: groupTestNow,
    systemCode: 'order_placed',
    params: const {'name': 'Riya'},
  ),
];

void main() {
  group('Group order screen goldens', () {
    storeScreenshot(
      '5_group',
      builder: () => _groupScreen(userId: joinerId, group: groupFixture()),
    );

    keyScreenTest(
      'Group',
      fileName: 'sizes_group',
      builder: () => _groupScreen(userId: joinerId, group: groupFixture()),
    );

    mobileScreenGoldenTest(
      'Joiner with a pending payment',
      fileName: 'group_order_pay_default',
      scenarios: {
        'pay': () => _groupScreen(userId: joinerId, group: groupFixture()),
      },
    );

    mobileScreenGoldenTest(
      'Host with every payment settled',
      fileName: 'group_order_place_order_ready',
      scenarios: {
        'place order ready': () => _groupScreen(
          userId: hostId,
          group: groupFixture(
            members: [
              hostFixture(),
              memberFixture(payment: MemberPaymentStatus.confirmed),
            ],
          ),
        ),
      },
    );

    mobileScreenGoldenTest(
      'Ordered with a meeting point and quick replies',
      fileName: 'group_order_handover_ordered',
      scenarios: {
        'handover': () => _groupScreen(
          userId: joinerId,
          group: groupFixture(
            status: GroupStatus.ordered,
            meetingPoint: const MeetingPoint(
              label: 'Hostel C gate',
              note: 'Near the tea stall',
            ),
            members: [
              hostFixture(),
              memberFixture(payment: MemberPaymentStatus.confirmed),
            ],
          ),
          messages: _handoverChat(),
        ),
      },
    );
  });
}

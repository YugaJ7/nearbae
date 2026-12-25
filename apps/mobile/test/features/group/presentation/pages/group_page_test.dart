import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/di/injection.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/core/platform/upi_launcher.dart';
import 'package:nearbae/features/group/domain/chat_message.dart';
import 'package:nearbae/features/group/domain/group.dart';
import 'package:nearbae/features/group/domain/group_change.dart';
import 'package:nearbae/features/group/presentation/bloc/group_bloc.dart';
import 'package:nearbae/features/group/presentation/chat/chat_bloc.dart';
import 'package:nearbae/features/safety/domain/safety_repository.dart';
import 'package:nearbae/l10n/gen/app_localizations_en.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../../../safety/fake_safety_repository.dart';
import '../../group_fixtures.dart';
import 'group_page_harness.dart';

const String _groupId = GroupPageHarness.groupId;

/// Frame length of [_settle].
const Duration _frame = Duration(milliseconds: 100);

/// Most fake time [_settle] waits. A repeating animation (an [NbSkeleton]
/// without reduce motion, a spinner) then fails the test at once instead of
/// spinning `pumpAndSettle` for its default 10 minutes.
const Duration _settleLimit = Duration(seconds: 5);

Future<void> _settle(WidgetTester tester) =>
    tester.pumpAndSettle(_frame, EnginePhase.sendSemanticsUpdate, _settleLimit);

Group _joinerPending() => groupFixture();

Group _hostToConfirm() => groupFixture(
  members: [
    hostFixture(),
    memberFixture(
      payment: MemberPaymentStatus.sent,
      method: GroupPaymentMethod.upi,
    ),
  ],
);

Group _hostUnsettled() => groupFixture();

Group _hostAllSettled() => groupFixture(
  members: [
    hostFixture(),
    memberFixture(payment: MemberPaymentStatus.confirmed),
  ],
);

Group _ordered({int version = 3}) => groupFixture(
  status: GroupStatus.ordered,
  version: version,
  meetingPoint: const MeetingPoint(label: 'Hostel C gate'),
  members: [
    hostFixture(),
    memberFixture(payment: MemberPaymentStatus.confirmed),
  ],
);

Group _hostNeeded() => groupFixture(
  status: GroupStatus.hostNeeded,
  hostIdOverride: null,
  hostUpiId: null,
  hostNeededSince: groupTestNow.subtract(const Duration(minutes: 3)),
  members: [
    memberFixture(),
    memberFixture(userId: joiner2Id, firstName: 'Kunal'),
  ],
);

/// Pumps the group page behind a [GoRouter] with reduce motion on, then
/// settles. [arrange] runs before the first frame (the bloc loads after it).
Future<GroupPageHarness> _pump(
  WidgetTester tester, {
  required String userId,
  required Result<Group, AppFailure> initial,
  Size size = const Size(390, 844),
  TextScaler? textScaler,
  void Function(GroupPageHarness harness)? arrange,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

  final harness = GroupPageHarness(currentUserId: userId, initial: initial);
  addTearDown(harness.dispose);
  // The page clock starts at [groupTestNow] and follows fake time.
  final start = tester.binding.clock.now();
  harness.now = () =>
      groupTestNow.add(tester.binding.clock.now().difference(start));
  arrange?.call(harness);

  final router = GoRouter(
    initialLocation: '/groups/$_groupId',
    routes: [
      GoRoute(path: '/', builder: (_, _) => const Text('home')),
      GoRoute(path: '/groups/:groupId', builder: (_, _) => harness.page()),
      GoRoute(
        path: '/ratings/:promptId',
        builder: (_, state) =>
            Text('rating:${state.pathParameters['promptId']}'),
      ),
    ],
  );
  addTearDown(router.dispose);

  await tester.pumpWidget(
    MaterialApp.router(
      theme: NbTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(disableAnimations: true, textScaler: textScaler),
        child: child!,
      ),
    ),
  );
  await _settle(tester);
  return harness;
}

NbButton _button(WidgetTester tester, String label) => tester.widget<NbButton>(
  find.byWidgetPredicate((w) => w is NbButton && w.label == label),
);

Future<void> _tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text).last);
  await _settle(tester);
}

Future<void> _resumeApp(WidgetTester tester) async {
  tester.binding
    ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
    ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await _settle(tester);
}

void main() {
  late BlocObserver previousObserver;
  late EventRecorder recorder;

  setUp(() {
    previousObserver = Bloc.observer;
    recorder = EventRecorder();
    Bloc.observer = recorder;
  });

  tearDown(() => Bloc.observer = previousObserver);

  testWidgets('loading shows the skeleton, then the group', (tester) async {
    final pending = Completer<Result<Group, AppFailure>>();
    final harness = await _pump(
      tester,
      userId: joinerId,
      initial: Ok(_joinerPending()),
      arrange: (harness) =>
          when(() => harness.groupRepo.getGroup(any()))
              .thenAnswer((_) => pending.future),
    );

    expect(harness.groupBloc.state, isA<GroupLoading>());
    expect(find.byType(NbSkeleton), findsWidgets);
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
    expect(find.text('Order group'), findsOneWidget);
    expect(find.byType(NbChatComposer), findsNothing);

    pending.complete(Ok(_joinerPending()));
    await _settle(tester);

    expect(harness.groupBloc.state, isA<GroupReady>());
    expect(find.byType(NbSkeleton), findsNothing);
    expect(find.text('Blinkit group'), findsOneWidget);
    expect(find.byType(NbChatComposer), findsOneWidget);
  });

  group('a failed first load retries with GroupEvent.refreshed', () {
    final cases = <String, (AppFailure, String, String)>{
      'offline': (
        const NetworkFailure(),
        'No internet connection',
        'Check your connection and try again.',
      ),
      'server waking': (
        const ServerUnavailableFailure(),
        'Nearbae is waking up',
        'Nearbae is waking up. This can take up to a minute.',
      ),
      'error': (
        const ApiFailure(statusCode: 429, code: 'THROTTLED'),
        'Something went wrong. Please try again.',
        'Too many tries. Try again later.',
      ),
    };
    for (final MapEntry(key: name, value: (failure, title, body))
        in cases.entries) {
      testWidgets(name, (tester) async {
        final harness = await _pump(
          tester,
          userId: joinerId,
          initial: Err(failure),
        );
        expect(find.text(title), findsOneWidget);
        expect(find.text(body), findsOneWidget);
        expect(find.byType(NbChatComposer), findsNothing);

        when(() => harness.groupRepo.getGroup(_groupId))
            .thenAnswer((_) async => Ok(_joinerPending()));
        await _tapText(tester, 'Try again');

        expect(
          recorder.eventsOf<GroupBloc>(),
          contains(const GroupEvent.refreshed()),
        );
        expect(harness.groupBloc.state, isA<GroupReady>());
        expect(find.text('Pay Riya ₹58 via UPI'), findsOneWidget);
      });
    }
  });

  testWidgets('joiner pays via UPI with the ARB note, then confirms it', (
    tester,
  ) async {
    final harness = await _pump(
      tester,
      userId: joinerId,
      initial: Ok(_joinerPending()),
    );
    when(
      () => harness.upi.launch(
        upiId: any(named: 'upiId'),
        name: any(named: 'name'),
        amountInr: any(named: 'amountInr'),
        note: any(named: 'note'),
      ),
    ).thenAnswer((_) async => UpiLaunchResult.launched);
    when(
      () => harness.groupRepo.markPayment(
        _groupId,
        method: GroupPaymentMethod.upi,
      ),
    ).thenAnswer(
      (_) async => Ok(
        groupFixture(
          version: 4,
          members: [
            hostFixture(),
            memberFixture(
              payment: MemberPaymentStatus.sent,
              method: GroupPaymentMethod.upi,
            ),
          ],
        ),
      ),
    );
    expect(find.text('Pay in cash'), findsOneWidget);

    await _tapText(tester, 'Pay Riya ₹58 via UPI');

    verify(
      () => harness.upi.launch(
        upiId: 'riya@upi',
        name: 'Riya',
        amountInr: 58,
        note: 'Nearbae order',
      ),
    ).called(1);
    expect(find.text('Did your payment go through?'), findsOneWidget);

    await _tapText(tester, 'Yes, I paid');

    verify(
      () => harness.groupRepo.markPayment(
        _groupId,
        method: GroupPaymentMethod.upi,
      ),
    ).called(1);
    expect(find.text('Did your payment go through?'), findsNothing);
    expect(find.text('Pay Riya ₹58 via UPI'), findsNothing);
    expect(find.text('Sent · waiting for host'), findsOneWidget);
  });

  testWidgets('UPI payee falls back to the ARB host label', (tester) async {
    final harness = await _pump(
      tester,
      userId: joinerId,
      initial: Ok(groupFixture(hostIdOverride: 'host-unknown')),
    );
    when(
      () => harness.upi.launch(
        upiId: any(named: 'upiId'),
        name: any(named: 'name'),
        amountInr: any(named: 'amountInr'),
        note: any(named: 'note'),
      ),
    ).thenAnswer((_) async => UpiLaunchResult.launched);

    await _tapText(tester, 'Pay Host ₹58 via UPI');

    verify(
      () => harness.upi.launch(
        upiId: 'riya@upi',
        name: 'Host',
        amountInr: 58,
        note: 'Nearbae order',
      ),
    ).called(1);
    await _tapText(tester, 'Not yet');
    expect(find.text('Did your payment go through?'), findsNothing);
    // SPEC §13: returning without confirming offers the manual fallback.
    expect(find.text('Pay manually'), findsOneWidget);
    expect(find.text('riya@upi'), findsOneWidget);
  });

  testWidgets('after a failed "I paid", the joiner can say so again without '
      'opening the UPI app', (tester) async {
    final harness = await _pump(
      tester,
      userId: joinerId,
      initial: Ok(_joinerPending()),
    );
    when(
      () => harness.groupRepo.markPayment(
        _groupId,
        method: GroupPaymentMethod.upi,
      ),
    ).thenAnswer((_) async => const Err(NetworkFailure()));

    for (var attempt = 0; attempt < 2; attempt++) {
      await _tapText(tester, "I've already paid");
      await _tapText(tester, 'Yes, I paid');
    }

    verify(
      () => harness.groupRepo.markPayment(
        _groupId,
        method: GroupPaymentMethod.upi,
      ),
    ).called(2);
    verifyNever(
      () => harness.upi.launch(
        upiId: any(named: 'upiId'),
        name: any(named: 'name'),
        amountInr: any(named: 'amountInr'),
        note: any(named: 'note'),
      ),
    );
  });

  testWidgets('"Pay in cash" proposes a cash payment', (tester) async {
    final harness = await _pump(
      tester,
      userId: joinerId,
      initial: Ok(_joinerPending()),
    );
    when(
      () => harness.groupRepo.markPayment(
        _groupId,
        method: GroupPaymentMethod.cash,
      ),
    ).thenAnswer(
      (_) async => Ok(
        groupFixture(
          version: 4,
          members: [
            hostFixture(),
            memberFixture(
              payment: MemberPaymentStatus.cashProposed,
              method: GroupPaymentMethod.cash,
            ),
          ],
        ),
      ),
    );

    await _tapText(tester, 'Pay in cash');

    verify(
      () => harness.groupRepo.markPayment(
        _groupId,
        method: GroupPaymentMethod.cash,
      ),
    ).called(1);
    expect(find.text('Cash · waiting for host'), findsOneWidget);
  });

  testWidgets('host cannot mark the order placed while a joiner is unsettled', (
    tester,
  ) async {
    await _pump(tester, userId: hostId, initial: Ok(_hostUnsettled()));

    expect(find.text('Waiting for payments and items'), findsOneWidget);
    expect(_button(tester, 'Mark order placed').onPressed, isNull);
  });

  testWidgets('host marks the order placed once everyone settled', (
    tester,
  ) async {
    final harness = await _pump(
      tester,
      userId: hostId,
      initial: Ok(_hostAllSettled()),
    );
    when(() => harness.groupRepo.markOrderPlaced(_groupId))
        .thenAnswer((_) async => Ok(_ordered(version: 4)));

    expect(
      find.text('Everyone has paid. Place the order in Blinkit first.'),
      findsOneWidget,
    );
    expect(_button(tester, 'Mark order placed').onPressed, isNotNull);

    await _tapText(tester, 'Mark order placed');

    verify(() => harness.groupRepo.markOrderPlaced(_groupId)).called(1);
    expect(find.text('Order placed'), findsOneWidget);
    expect(find.text('I got my items'), findsOneWidget);
  });

  testWidgets(
    'ordered joiner sees the handover card and quick replies, sends one and '
    'marks received',
    (tester) async {
      final harness = await _pump(
        tester,
        userId: joinerId,
        initial: Ok(_ordered()),
      );
      when(
        () => harness.chatRepo.sendMessage(
          _groupId,
          clientMessageId: any(named: 'clientMessageId'),
          body: any(named: 'body'),
        ),
      ).thenAnswer(
        (_) async => Ok(
          ChatMessage(
            id: 'msg-1',
            type: ChatMessageType.text,
            body: 'On my way',
            createdAt: groupTestNow,
            clientMessageId: 'client-1',
            senderId: joinerId,
          ),
        ),
      );
      when(() => harness.groupRepo.markReceived(_groupId)).thenAnswer(
        (_) async => Ok(
          groupFixture(
            status: GroupStatus.ordered,
            version: 5,
            meetingPoint: const MeetingPoint(label: 'Hostel C gate'),
            members: [
              hostFixture(),
              memberFixture(
                payment: MemberPaymentStatus.confirmed,
                receivedAt: groupTestNow,
              ),
            ],
          ),
        ),
      );

      expect(find.text('YOUR ITEMS'), findsOneWidget);
      expect(
        find.text(
          'Pick them up from Riya at Hostel C gate. Mark them received '
          'after the handover.',
        ),
        findsOneWidget,
      );
      for (final reply in ['On my way', "I'm at the gate", 'Order arrived']) {
        expect(find.text(reply), findsOneWidget);
      }
      expect(find.text('Pay in cash'), findsNothing);

      await _tapText(tester, 'On my way');
      verify(
        () => harness.chatRepo.sendMessage(
          _groupId,
          clientMessageId: any(named: 'clientMessageId'),
          body: 'On my way',
        ),
      ).called(1);

      await _tapText(tester, 'I got my items');
      verify(() => harness.groupRepo.markReceived(_groupId)).called(1);
      expect(find.text('I got my items'), findsNothing);
      expect(
        find.text('Waiting for 1 person to mark received'),
        findsOneWidget,
      );
    },
  );

  group('ended', () {
    testWidgets('completed with a rating prompt opens the rating screen', (
      tester,
    ) async {
      final harness = await _pump(
        tester,
        userId: joinerId,
        initial: Ok(_ordered()),
      );

      harness.changes.add(
        const GroupChange(
          groupId: _groupId,
          version: 9,
          deleted: true,
          closeReason: GroupCloseReason.completed,
          ratingPromptId: 'prompt-7',
        ),
      );
      await _settle(tester);

      expect(find.text('rating:prompt-7'), findsOneWidget);
      expect(
        recorder.eventsOf<ChatBloc>().whereType<ChatGroupEnded>(),
        hasLength(1),
      );
    });

    testWidgets('completed without a prompt shows the ended screen', (
      tester,
    ) async {
      final harness = await _pump(
        tester,
        userId: joinerId,
        initial: Ok(_ordered()),
      );

      harness.changes.add(
        const GroupChange(
          groupId: _groupId,
          version: 9,
          deleted: true,
          closeReason: GroupCloseReason.completed,
        ),
      );
      await _settle(tester);

      expect(find.text('This group has ended'), findsOneWidget);
      expect(find.text('Order complete. Thanks for pooling!'), findsOneWidget);
      expect(find.byType(NbChatComposer), findsNothing);
      expect(
        recorder.eventsOf<ChatBloc>().whereType<ChatGroupEnded>(),
        hasLength(1),
      );
    });

    testWidgets('leaving asks first, then shows "You left the group."', (
      tester,
    ) async {
      final harness = await _pump(
        tester,
        userId: joinerId,
        initial: Ok(_joinerPending()),
      );
      when(() => harness.groupRepo.leave(_groupId)).thenAnswer(
        (_) async => Ok(
          groupFixture(
            version: 4,
            members: [hostFixture(), memberFixture(active: false)],
          ),
        ),
      );

      await tester.tap(find.bySemanticsLabel('More group options'));
      await _settle(tester);
      await _tapText(tester, 'Leave group');

      expect(find.text('Leave this group?'), findsOneWidget);
      verifyNever(() => harness.groupRepo.leave(any()));

      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Leave group'),
        ),
      );
      await _settle(tester);

      verify(() => harness.groupRepo.leave(_groupId)).called(1);
      expect(harness.groupBloc.state, const GroupState.ended(left: true));
      expect(find.text('You left the group.'), findsOneWidget);
      expect(find.text('This group has ended'), findsNothing);
      expect(find.byType(NbChatComposer), findsNothing);
      expect(
        recorder.eventsOf<ChatBloc>().whereType<ChatGroupEnded>(),
        hasLength(1),
      );

      // Nothing to catch up on once the group is over.
      recorder.clear();
      await _resumeApp(tester);
      expect(recorder.eventsOf<Object>(), isEmpty);

      await _tapText(tester, 'Back to home');
      expect(find.text('home'), findsOneWidget);
    });

    testWidgets('a leaving host is reminded to refund whoever paid', (
      tester,
    ) async {
      await _pump(tester, userId: hostId, initial: Ok(_hostToConfirm()));

      await tester.tap(find.bySemanticsLabel('More group options'));
      await _settle(tester);
      await _tapText(tester, 'Leave group');

      expect(
        find.text('If anyone already paid you, refund them outside the app.'),
        findsOneWidget,
      );
    });

    testWidgets('a closed group shows the ended screen and goes home', (
      tester,
    ) async {
      await _pump(
        tester,
        userId: joinerId,
        initial: Ok(groupFixture(status: GroupStatus.closed)),
      );

      expect(find.text('This group has ended'), findsOneWidget);
      expect(find.byType(NbChatComposer), findsNothing);
      expect(
        recorder.eventsOf<ChatBloc>().whereType<ChatGroupEnded>(),
        hasLength(1),
      );

      await _tapText(tester, 'Back to home');
      expect(find.text('home'), findsOneWidget);
    });
  });

  for (final (name, group) in [
    ('an open group', _joinerPending()),
    ('a group without a host', _hostNeeded()),
  ]) {
    testWidgets('a joiner can set the meeting point in $name', (tester) async {
      await _pump(tester, userId: joinerId, initial: Ok(group));

      final button = find.widgetWithText(
        NbButton,
        AppLocalizationsEn().group_meeting_point_set,
        skipOffstage: false,
      );
      await tester.scrollUntilVisible(
        button,
        100,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.widget<NbButton>(button).onPressed, isNotNull);
    });
  }

  group('host needed', () {
    testWidgets('the "closes in N min" countdown follows the clock', (
      tester,
    ) async {
      await _pump(tester, userId: joinerId, initial: Ok(_hostNeeded()));
      expect(find.textContaining('closes in 7 min'), findsOneWidget);

      await tester.pump(const Duration(minutes: 1));
      expect(find.textContaining('closes in 6 min'), findsOneWidget);

      await tester.pump(const Duration(minutes: 2));
      expect(find.textContaining('closes in 4 min'), findsOneWidget);
    });

    testWidgets('"I\'ll order" makes the joiner host and ends the countdown', (
      tester,
    ) async {
      final harness = await _pump(
        tester,
        userId: joinerId,
        initial: Ok(_hostNeeded()),
      );
      when(() => harness.groupRepo.becomeHost(_groupId)).thenAnswer(
        (_) async => Ok(
          groupFixture(
            version: 4,
            hostIdOverride: joinerId,
            members: [
              memberFixture(
                role: GroupMemberRole.host,
                payment: MemberPaymentStatus.notApplicable,
              ),
              memberFixture(userId: joiner2Id, firstName: 'Kunal'),
            ],
          ),
        ),
      );
      expect(find.textContaining('No host yet'), findsOneWidget);

      await _tapText(tester, "I'll order");

      verify(() => harness.groupRepo.becomeHost(_groupId)).called(1);
      expect(find.textContaining('No host yet'), findsNothing);
      expect(find.text('Mark order placed'), findsOneWidget);

      await tester.pump(const Duration(minutes: 1));
      expect(find.textContaining('No host yet'), findsNothing);
    });
  });

  testWidgets('resuming the app refreshes the group and catches up on chat', (
    tester,
  ) async {
    final harness = await _pump(
      tester,
      userId: joinerId,
      initial: Ok(_joinerPending()),
    );
    recorder.clear();

    await _resumeApp(tester);

    expect(recorder.eventsOf<GroupBloc>(), [const GroupEvent.appResumed()]);
    // The bloc itself follows up with an internal outbox flush.
    expect(
      recorder.eventsOf<ChatBloc>().whereType<ChatReconnected>(),
      hasLength(1),
    );
    verify(() => harness.groupRepo.getGroup(_groupId)).called(2);
  });

  testWidgets('a failed action shows a snack and clears the message', (
    tester,
  ) async {
    final harness = await _pump(
      tester,
      userId: hostId,
      initial: Ok(_hostAllSettled()),
    );
    when(() => harness.groupRepo.markOrderPlaced(_groupId)).thenAnswer(
      (_) async =>
          const Err(ApiFailure(statusCode: 409, code: 'PAYMENTS_NOT_SETTLED')),
    );

    await _tapText(tester, 'Mark order placed');

    expect(find.text('Every payment must be confirmed first'), findsOneWidget);
    final state = harness.groupBloc.state;
    expect(state, isA<GroupReady>());
    expect((state as GroupReady).transientMessage, isNull);
  });

  testWidgets('the menu reports a chosen member with the group', (
    tester,
  ) async {
    final safety = FakeSafetyRepository();
    getIt.registerSingleton<SafetyRepository>(safety);
    addTearDown(() => getIt.unregister<SafetyRepository>());
    await _pump(
      tester,
      userId: hostId,
      initial: Ok(
        groupFixture(
          status: GroupStatus.ordered,
          members: [
            hostFixture(),
            memberFixture(payment: MemberPaymentStatus.confirmed),
            memberFixture(
              userId: joiner2Id,
              firstName: 'Kunal',
              payment: MemberPaymentStatus.confirmed,
            ),
          ],
        ),
      ),
    );

    await tester.tap(find.bySemanticsLabel('More group options'));
    await _settle(tester);
    await _tapText(tester, 'Report or block');
    await _tapText(tester, 'Kunal');
    await _tapText(tester, 'Spam');
    await _tapText(tester, 'Send report');

    expect(safety.reports.single.userId, joiner2Id);
    expect(safety.reports.single.groupId, _groupId);
    expect(find.text('Report sent'), findsOneWidget);
  });

  group('no overflow at 360 wide with 1.3x text', () {
    final cases = <String, (String, Group Function())>{
      'joiner pay': (joinerId, _joinerPending),
      'host unsettled': (hostId, _hostUnsettled),
      'host ready': (hostId, _hostAllSettled),
      'host confirming a payment': (hostId, _hostToConfirm),
      'ordered joiner': (joinerId, _ordered),
      'host needed': (joinerId, _hostNeeded),
    };
    for (final MapEntry(key: name, value: (userId, build)) in cases.entries) {
      testWidgets(name, (tester) async {
        final harness = await _pump(
          tester,
          userId: userId,
          initial: Ok(build()),
          size: const Size(360, 800),
          textScaler: const TextScaler.linear(1.3),
        );

        expect(harness.groupBloc.state, isA<GroupReady>());
        expect(tester.takeException(), isNull);

        await tester.drag(find.byType(ListView).first, const Offset(0, -2000));
        await _settle(tester);
        expect(tester.takeException(), isNull);
      });
    }
  });
}

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/notifications/domain/inbox_item.dart';
import 'package:nearbae/features/notifications/presentation/cubit/inbox_cubit.dart';
import 'package:nearbae/features/notifications/presentation/inbox_formatters.dart';
import 'package:nearbae/features/notifications/presentation/pages/inbox_page.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../fake_notifications_repository.dart';

final _now = DateTime(2026, 12, 20, 21, 30);

void main() {
  late FakeNotificationsRepository repo;
  late InboxCubit cubit;
  late List<String> opened;

  setUp(() {
    repo = FakeNotificationsRepository();
    cubit = InboxCubit(repo);
    opened = [];
  });

  tearDown(() async {
    await cubit.close();
    await repo.close();
  });

  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: NbTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: true,
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        ),
        home: BlocProvider<InboxCubit>.value(
          value: cubit,
          child: InboxPage(onOpenRoute: opened.add, clock: () => _now),
        ),
      ),
    );
    await tester.pump();
  }

  InboxPageData sample() => InboxPageData(
    unreadCount: 1,
    items: [
      inboxItem(
        'new',
        isRead: false,
        createdAt: _now.subtract(const Duration(minutes: 2)),
      ),
      inboxItem(
        'pay',
        kind: InboxItemKind.payment,
        body: 'Aman paid ₹58',
        route: '/groups/g1',
        createdAt: DateTime(2026, 12, 20, 9, 6),
      ),
      inboxItem(
        'yesterday',
        kind: InboxItemKind.nearby,
        body: 'Riya is ordering on Blinkit, ~100 m away. Need anything?',
        route: '/nearby',
        createdAt: DateTime(2026, 12, 19, 20, 30),
      ),
      inboxItem(
        'old',
        kind: InboxItemKind.message,
        body: 'Riya: on my way',
        route: '/groups/g0',
        createdAt: DateTime(2026, 12, 1, 8),
      ),
    ],
  );

  testWidgets('groups by day, shows ages and marks new rows', (tester) async {
    repo.onList = (_) => Ok(sample());
    await cubit.load();
    await pump(tester);

    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Yesterday'), findsOneWidget);
    expect(find.text('Tue, Dec 1'), findsOneWidget);
    expect(find.text('2 min ago'), findsOneWidget);
    expect(find.text('9:06 AM'), findsOneWidget);
    expect(find.byType(NbUnreadDot), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        'Unread, Aman wants to add 1 item to your order, 2 min ago',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Aman paid ₹58'));
    expect(opened, ['/groups/g1']);
  });

  testWidgets('skeleton, empty, offline with retry, server waking', (
    tester,
  ) async {
    final page = Completer<Result<InboxPageData, AppFailure>>();
    repo.onList = (_) => page.future;
    unawaited(cubit.load());
    await pump(tester);
    expect(find.byType(NbSkeleton), findsWidgets);

    page.complete(const Ok(InboxPageData(items: [], unreadCount: 0)));
    await tester.pumpAndSettle();
    expect(find.text('No notifications yet'), findsOneWidget);

    repo.onList = (_) => const Err(ServerUnavailableFailure());
    unawaited(cubit.load());
    await tester.pumpAndSettle();
    expect(find.text('Nearbae is waking up'), findsOneWidget);

    repo.onList = (_) => const Err(NetworkFailure());
    unawaited(cubit.load());
    await tester.pumpAndSettle();
    expect(find.text('No internet connection.'), findsOneWidget);

    repo.onList = (_) => Ok(sample());
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Aman paid ₹58'), findsOneWidget);
  });

  testWidgets('a short first page can still load older rows', (tester) async {
    repo.onList = (before) => Ok(
      before == null
          ? InboxPageData(
              items: [inboxItem('b')],
              unreadCount: 0,
              nextBefore: 'b',
            )
          : InboxPageData(
              items: [inboxItem('a', body: 'Older row')],
              unreadCount: 0,
            ),
    );
    await cubit.load();
    await pump(tester);

    await tester.tap(find.text('Show more'));
    await tester.pumpAndSettle();
    expect(find.text('Older row'), findsOneWidget);
    expect(find.text('Show more'), findsNothing);
  });

  testWidgets('no overflow at 360 px and 1.3x text; rows are 48 px tall', (
    tester,
  ) async {
    repo.onList = (_) => Ok(sample());
    await cubit.load();
    await pump(tester, size: const Size(360, 800), textScale: 1.3);
    expect(tester.takeException(), isNull);
    expect(
      tester
          .getSize(
            find.ancestor(
              of: find.text('Aman paid ₹58'),
              matching: find.byType(NbPressable),
            ),
          )
          .height,
      greaterThanOrEqualTo(48),
    );
  });

  test('inboxRoute keeps allowed targets and opens the group for a match', () {
    String open(String route) => inboxRoute(inboxItem('x', route: route));
    expect(open('/requests/incoming/r1'), '/requests/incoming/r1');
    expect(open('/groups/g1'), '/groups/g1');
    expect(open('/ratings/p1'), '/ratings/p1');
    expect(open('/nearby'), '/nearby');
    expect(open('/match/g1'), '/groups/g1');
    expect(open('/runs/1'), '/');
    expect(open('https://evil.example/x'), '/');
  });

  testWidgets('rows are marked read only while the inbox is visible', (
    tester,
  ) async {
    void arrive(String id) => repo.incomingEvents.add((
      item: inboxItem(id, isRead: false),
      unreadCount: 1,
    ));
    repo.onList = (_) =>
        Ok(InboxPageData(items: [inboxItem('a')], unreadCount: 0));
    await cubit.load();
    await pump(tester);

    NavigatorState navigator() => tester.state(find.byType(Navigator));
    navigator().push(
      MaterialPageRoute<void>(builder: (_) => const Text('covering')),
    );
    await tester.pumpAndSettle();
    arrive('b');
    await tester.pumpAndSettle();
    expect(repo.markAllCalls, 0);
    navigator().pop();
    await tester.pumpAndSettle();
    expect(repo.markAllCalls, 1);

    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    arrive('c');
    await tester.idle();
    expect(repo.markAllCalls, 1);
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(repo.markAllCalls, 2);
  });

  testWidgets('a failed "Show more" is announced once per failure', (
    tester,
  ) async {
    repo.onList = (before) => before == null
        ? Ok(
            InboxPageData(
              items: [inboxItem('b')],
              unreadCount: 0,
              nextBefore: 'b',
            ),
          )
        : const Err(NetworkFailure());
    await cubit.load();
    await pump(tester);
    await tester.tap(find.text('Show more'));
    await tester.pumpAndSettle();
    expect(find.text('No internet connection.'), findsOneWidget);

    ScaffoldMessenger.of(tester.element(find.byType(InboxPage)))
        .removeCurrentSnackBar();
    await tester.pumpAndSettle();
    repo.incomingEvents.add((item: inboxItem('c'), unreadCount: 0));
    await tester.pumpAndSettle();
    expect(find.text('No internet connection.'), findsNothing);
  });
}

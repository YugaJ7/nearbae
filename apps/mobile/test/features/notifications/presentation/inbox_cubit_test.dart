import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/notifications/domain/inbox_item.dart';
import 'package:nearbae/features/notifications/presentation/cubit/inbox_cubit.dart';

import '../fake_notifications_repository.dart';

void main() {
  late FakeNotificationsRepository repo;
  late InboxCubit cubit;

  setUp(() {
    repo = FakeNotificationsRepository();
    cubit = InboxCubit(repo);
  });

  tearDown(() async {
    await cubit.close();
    await repo.close();
  });

  List<InboxItem> items() => (cubit.state as InboxLoaded).items;
  List<String> ids() => [for (final item in items()) item.id];

  test('opening marks everything read but keeps the dots', () async {
    repo.onList = (_) => Ok(
      InboxPageData(
        items: [inboxItem('b', isRead: false), inboxItem('a')],
        unreadCount: 1,
      ),
    );

    await cubit.load();
    await pumpEventQueue();

    expect(repo.markAllCalls, 1);
    expect(items().map((item) => item.isRead), [false, true]);
  });

  test('does not call the server when nothing is unread', () async {
    repo.onList = (_) =>
        Ok(InboxPageData(items: [inboxItem('a')], unreadCount: 0));
    await cubit.load();
    expect(repo.markAllCalls, 0);
  });

  test('maps empty, offline and error', () async {
    await cubit.load();
    expect(cubit.state, const InboxState.empty());

    repo.onList = (_) => const Err(NetworkFailure());
    await cubit.load();
    expect(cubit.state, const InboxState.offline());

    repo.onList = (_) => const Err(ServerUnavailableFailure());
    await cubit.load();
    expect(cubit.state, isA<InboxError>());
  });

  test('loadMore appends once, without rows already shown', () async {
    final second = Completer<Result<InboxPageData, AppFailure>>();
    repo.onList = (before) => before == null
        ? Ok(
            InboxPageData(
              items: [inboxItem('c'), inboxItem('b')],
              unreadCount: 0,
              nextBefore: 'b',
            ),
          )
        : second.future;
    await cubit.load();

    unawaited(cubit.loadMore());
    unawaited(cubit.loadMore());
    second.complete(
      Ok(
        InboxPageData(items: [inboxItem('b'), inboxItem('a')], unreadCount: 0),
      ),
    );
    await pumpEventQueue();

    expect(repo.listCalls, 2);
    expect(ids(), ['c', 'b', 'a']);
    expect((cubit.state as InboxLoaded).nextBefore, isNull);
  });

  test('a failed loadMore keeps the list and can be retried', () async {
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
    await cubit.loadMore();

    final state = cubit.state as InboxLoaded;
    expect(state.loadMoreFailure, isA<NetworkFailure>());
    expect(state.isLoadingMore, isFalse);
    expect(state.nextBefore, 'b');
  });

  test('a live chat row moves to the top instead of doubling', () async {
    repo.onList = (_) => Ok(
      InboxPageData(items: [inboxItem('b'), inboxItem('chat')], unreadCount: 0),
    );
    await cubit.load();

    repo.incomingEvents.add((
      item: inboxItem('chat', body: 'Riya: here', isRead: false),
      unreadCount: 1,
    ));
    await pumpEventQueue();

    expect(ids(), ['chat', 'b']);
    expect(items().first.body, 'Riya: here');
    expect(items().first.isRead, isFalse);
    expect(repo.markAllCalls, 1);
  });

  test('keeps a row that arrives while the first page is loading', () async {
    final page = Completer<Result<InboxPageData, AppFailure>>();
    repo.onList = (_) => page.future;
    unawaited(cubit.load());
    await pumpEventQueue();
    repo.incomingEvents.add((
      item: inboxItem('new', isRead: false),
      unreadCount: 1,
    ));
    await pumpEventQueue();
    page.complete(Ok(InboxPageData(items: [inboxItem('a')], unreadCount: 0)));
    await pumpEventQueue();

    expect(ids(), ['new', 'a']);
    expect(repo.markAllCalls, 1);
  });

  test('a reconnect refetches; a failed refetch keeps the list', () async {
    repo.onList = (_) =>
        Ok(InboxPageData(items: [inboxItem('a')], unreadCount: 0));
    await cubit.load();

    repo.onList = (_) => Ok(
      InboxPageData(
        items: [inboxItem('missed', isRead: false), inboxItem('a')],
        unreadCount: 1,
      ),
    );
    repo.resyncs.add(null);
    await pumpEventQueue();
    expect(ids(), ['missed', 'a']);

    repo.onList = (_) => const Err(NetworkFailure());
    repo.resyncs.add(null);
    await pumpEventQueue();
    expect(ids(), ['missed', 'a']);
  });

  test('marks nothing while hidden and catches up when shown', () async {
    repo.onList = (_) =>
        Ok(InboxPageData(items: [inboxItem('a')], unreadCount: 0));
    await cubit.load();
    cubit.setVisible(isVisible: false);
    repo.incomingEvents.add((
      item: inboxItem('new', isRead: false),
      unreadCount: 1,
    ));
    await pumpEventQueue();
    expect(ids(), ['new', 'a']);
    expect(repo.markAllCalls, 0);

    cubit
      ..setVisible(isVisible: true)
      ..setVisible(isVisible: true);
    expect(repo.markAllCalls, 1);
  });

  test('a refresh keeps a row that arrived while it was running', () async {
    repo.onList = (_) =>
        Ok(InboxPageData(items: [inboxItem('a')], unreadCount: 0));
    await cubit.load();

    final page = Completer<Result<InboxPageData, AppFailure>>();
    repo.onList = (_) => page.future;
    repo.resyncs.add(null);
    await pumpEventQueue();
    repo.incomingEvents.add((
      item: inboxItem('new', isRead: false),
      unreadCount: 1,
    ));
    await pumpEventQueue();
    page.complete(Ok(InboxPageData(items: [inboxItem('a')], unreadCount: 0)));
    await pumpEventQueue();

    expect(ids(), ['new', 'a']);
  });

  test('an older refresh cannot replace a newer one', () async {
    repo.onList = (_) =>
        Ok(InboxPageData(items: [inboxItem('a')], unreadCount: 0));
    await cubit.load();

    final older = Completer<Result<InboxPageData, AppFailure>>();
    repo.onList = (_) => older.future;
    repo.resyncs.add(null);
    await pumpEventQueue();
    repo.onList = (_) => Ok(
      InboxPageData(items: [inboxItem('b'), inboxItem('a')], unreadCount: 0),
    );
    repo.resyncs.add(null);
    await pumpEventQueue();
    older.complete(Ok(InboxPageData(items: [inboxItem('a')], unreadCount: 0)));
    await pumpEventQueue();

    expect(ids(), ['b', 'a']);
  });

  test('an old page is dropped when a refresh moved the cursor', () async {
    InboxPageData first(String id) =>
        InboxPageData(items: [inboxItem(id)], unreadCount: 0, nextBefore: id);
    final oldPage = Completer<Result<InboxPageData, AppFailure>>();
    final newPage = Completer<Result<InboxPageData, AppFailure>>();
    repo.onList = (before) => switch (before) {
      null => Ok(first('m')),
      'm' => oldPage.future,
      _ => newPage.future,
    };
    await cubit.load();
    unawaited(cubit.loadMore());

    repo.onList = (before) => before == null ? Ok(first('z')) : newPage.future;
    repo.resyncs.add(null);
    await pumpEventQueue();
    unawaited(cubit.loadMore());
    oldPage.complete(
      Ok(InboxPageData(items: [inboxItem('gap')], unreadCount: 0)),
    );
    await pumpEventQueue();
    expect(ids(), ['z']);

    newPage.complete(
      Ok(InboxPageData(items: [inboxItem('y')], unreadCount: 0)),
    );
    await pumpEventQueue();
    expect(ids(), ['z', 'y']);
  });
}

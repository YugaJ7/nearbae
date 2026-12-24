import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/notifications/domain/inbox_item.dart';
import 'package:nearbae/features/notifications/presentation/cubit/unread_notifications_cubit.dart';

import '../fake_notifications_repository.dart';

void main() {
  late FakeNotificationsRepository repo;
  late UnreadNotificationsCubit cubit;

  Result<InboxPageData, AppFailure> count(int unread) =>
      Ok(InboxPageData(items: const [], unreadCount: unread));

  setUp(() {
    repo = FakeNotificationsRepository()..onList = (_) => count(2);
    cubit = UnreadNotificationsCubit(repo);
  });

  tearDown(() async {
    await cubit.close();
    await repo.close();
  });

  test('fetches on start, then follows live rows and "all read"', () async {
    cubit
      ..start()
      ..start();
    await pumpEventQueue();
    expect(repo.listCalls, 1);
    expect(cubit.state, 2);

    repo.incomingEvents.add((item: inboxItem('a'), unreadCount: 3));
    await pumpEventQueue();
    expect(cubit.state, 3);

    repo.onList = (_) => count(0);
    await repo.markAllRead();
    await pumpEventQueue();
    expect(cubit.state, 0);
  });

  test('recounts after "all read": a row may have arrived meanwhile', () async {
    cubit.start();
    await pumpEventQueue();
    repo.onList = (_) => count(1);
    await repo.markAllRead();
    await pumpEventQueue();
    expect(cubit.state, 1);
  });

  test('a slow refresh cannot bring back an old count', () async {
    final slow = Completer<Result<InboxPageData, AppFailure>>();
    repo.onList = (_) => slow.future;
    cubit.start();
    await pumpEventQueue();
    repo.onList = (_) => count(0);
    await repo.markAllRead();
    await pumpEventQueue();
    slow.complete(count(5));
    await pumpEventQueue();
    expect(cubit.state, 0);
  });

  test('a tapped push is marked read and recounted', () async {
    cubit.start();
    await pumpEventQueue();
    repo.onList = (_) => count(1);
    await cubit.markRead('row-1');
    expect(repo.markedIds, ['row-1']);
    expect(cubit.state, 1);
  });

  test('refreshes after a reconnect and keeps the count on failure', () async {
    cubit.start();
    await pumpEventQueue();
    repo.onList = (_) => const Err(NetworkFailure());
    repo.resyncs.add(null);
    await pumpEventQueue();
    expect(repo.listCalls, 2);
    expect(cubit.state, 2);
  });

  test('stop clears the count and ignores the old user', () async {
    final slow = Completer<Result<InboxPageData, AppFailure>>();
    repo.onList = (_) => slow.future;
    cubit
      ..start()
      ..stop();
    slow.complete(count(9));
    repo.incomingEvents.add((item: inboxItem('a'), unreadCount: 4));
    await pumpEventQueue();
    expect(cubit.state, 0);
  });
}

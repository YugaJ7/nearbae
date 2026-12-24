import 'dart:async';

import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/notifications/domain/inbox_item.dart';
import 'package:nearbae/features/notifications/domain/notifications_repository.dart';

/// In-memory [NotificationsRepository] with scripted pages.
final class FakeNotificationsRepository implements NotificationsRepository {
  final StreamController<({InboxItem item, int unreadCount})> incomingEvents =
      StreamController.broadcast();
  final StreamController<void> resyncs = StreamController.broadcast();
  final StreamController<void> allReads = StreamController.broadcast();

  /// Answers [list]; receives the cursor.
  FutureOr<Result<InboxPageData, AppFailure>> Function(String? before) onList =
      (_) => const Ok(InboxPageData(items: [], unreadCount: 0));

  int listCalls = 0;
  int markAllCalls = 0;
  final List<String> markedIds = [];

  @override
  Stream<({InboxItem item, int unreadCount})> get incoming =>
      incomingEvents.stream;

  @override
  Stream<void> get resyncNeeded => resyncs.stream;

  @override
  Stream<void> get allRead => allReads.stream;

  @override
  Future<Result<InboxPageData, AppFailure>> list({
    String? before,
    int? limit,
  }) async {
    listCalls++;
    return await onList(before);
  }

  @override
  Future<Result<void, AppFailure>> markRead(String id) async {
    markedIds.add(id);
    return const Ok(null);
  }

  @override
  Future<Result<void, AppFailure>> markAllRead() async {
    markAllCalls++;
    allReads.add(null);
    return const Ok(null);
  }

  Future<void> close() async {
    await incomingEvents.close();
    await resyncs.close();
    await allReads.close();
  }
}

/// An inbox row for tests.
InboxItem inboxItem(
  String id, {
  InboxItemKind kind = InboxItemKind.request,
  String body = 'Aman wants to add 1 item to your order',
  String route = '/requests/incoming/r1',
  DateTime? createdAt,
  bool isRead = true,
}) => InboxItem(
  id: id,
  kind: kind,
  body: body,
  route: route,
  createdAt: createdAt ?? DateTime(2026, 12, 20, 21).toUtc(),
  isRead: isRead,
);

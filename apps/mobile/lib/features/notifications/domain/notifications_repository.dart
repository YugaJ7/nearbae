import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/notifications/domain/inbox_item.dart';

/// Contract for the user's notification inbox.
abstract interface class NotificationsRepository {
  /// Rows that arrive while the app is open, with the new unread total.
  Stream<({InboxItem item, int unreadCount})> get incoming;

  /// Emits when the live connection is (re)established and lists may be stale.
  Stream<void> get resyncNeeded;

  /// Emits after [markAllRead] succeeded.
  Stream<void> get allRead;

  /// Fetches a page of the inbox, newest first.
  Future<Result<InboxPageData, AppFailure>> list({String? before, int? limit});

  /// Marks one row read.
  Future<Result<void, AppFailure>> markRead(String id);

  /// Marks every row read.
  Future<Result<void, AppFailure>> markAllRead();
}

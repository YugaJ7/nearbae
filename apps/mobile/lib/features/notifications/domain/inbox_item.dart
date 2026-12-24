// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:freezed_annotation/freezed_annotation.dart';

part 'inbox_item.freezed.dart';

/// What an inbox row is about; decides its icon.
enum InboxItemKind { nearby, request, payment, order, message, other }

/// One row of the notification inbox.
@freezed
abstract class InboxItem with _$InboxItem {
  /// Creates an [InboxItem].
  const factory InboxItem({
    required String id,
    required InboxItemKind kind,

    /// Text rendered by the server.
    required String body,

    /// Deep link as sent by the server; not yet checked against the allow-list.
    required String route,
    required DateTime createdAt,
    required bool isRead,
  }) = _InboxItem;
}

/// A cursor-paginated slice of the inbox, newest first.
@freezed
abstract class InboxPageData with _$InboxPageData {
  /// Creates an [InboxPageData].
  const factory InboxPageData({
    required List<InboxItem> items,
    required int unreadCount,
    String? nextBefore,
  }) = _InboxPageData;
}

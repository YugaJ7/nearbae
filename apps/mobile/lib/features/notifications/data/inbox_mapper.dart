import 'package:nearbae/features/notifications/domain/inbox_item.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

/// Maps [api.Notification] to domain [InboxItem].
extension ApiNotificationMapper on api.Notification {
  /// Converts this API notification into an [InboxItem].
  InboxItem toDomain() => InboxItem(
    id: id.value,
    kind: _kindOf(type, category),
    body: body,
    route: data.route,
    createdAt: createdAt,
    isRead: readAt != null,
  );
}

/// Maps [api.NotificationPage] to domain [InboxPageData].
extension ApiNotificationPageMapper on api.NotificationPage {
  /// Converts this API page into an [InboxPageData].
  InboxPageData toDomain() => InboxPageData(
    items: [for (final item in items) item.toDomain()],
    unreadCount: unreadCount,
    nextBefore: nextBefore?.value,
  );
}

InboxItemKind _kindOf(
  api.NotificationType type,
  api.NotificationCategory category,
) {
  const payments = {
    api.NotificationTypeValue.paymentSent,
    api.NotificationTypeValue.paymentConfirmed,
    api.NotificationTypeValue.paymentRejected,
    api.NotificationTypeValue.paymentReminder,
    api.NotificationTypeValue.refundDue,
  };
  if (type case api.NotificationTypeKnown(:final value)
      when payments.contains(value)) {
    return InboxItemKind.payment;
  }
  return switch (category) {
    api.NotificationCategoryKnown(:final value) => switch (value) {
      api.NotificationCategoryValue.nearbyOrders => InboxItemKind.nearby,
      api.NotificationCategoryValue.requests => InboxItemKind.request,
      api.NotificationCategoryValue.orderUpdates => InboxItemKind.order,
      api.NotificationCategoryValue.messages => InboxItemKind.message,
      api.NotificationCategoryValue.orderRuns ||
      api.NotificationCategoryValue.system => InboxItemKind.other,
    },
    api.NotificationCategoryUnknown() => InboxItemKind.other,
  };
}

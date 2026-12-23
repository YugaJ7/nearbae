import 'package:nearbae/features/intent/data/intent_mapper.dart';
import 'package:nearbae/features/orders/domain/order_history_entry.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

/// Maps [api.MemberRole] to domain [OrderRole].
extension ApiMemberRoleToOrderRoleMapper on api.MemberRole {
  /// Converts this API member role into a domain [OrderRole].
  OrderRole toOrderRole() => switch (this) {
    api.MemberRoleKnown(:final value) => switch (value) {
      api.MemberRoleValue.host => OrderRole.host,
      api.MemberRoleValue.joiner => OrderRole.joiner,
    },
    api.MemberRoleUnknown() => OrderRole.joiner,
  };
}

/// Maps [api.OrderHistoryItem] to domain [OrderHistoryEntry].
extension ApiOrderHistoryItemMapper on api.OrderHistoryItem {
  /// Converts this API item into a domain [OrderHistoryEntry].
  OrderHistoryEntry toDomain() => OrderHistoryEntry(
    id: id.value,
    closedAt: closedAt,
    platform: platform.toDomain(),
    groupSize: groupSize,
    role: role.toOrderRole(),
    cartValueInr: cartValueInr.value,
    shareInr: shareInr.value,
    feeSavedInr: feeSavedInr.value,
    coMembers: List<String>.unmodifiable(coMembers),
  );
}

/// Maps [api.OrderHistoryPageTotals] to domain [OrderHistoryTotals].
extension ApiOrderHistoryPageTotalsMapper on api.OrderHistoryPageTotals {
  /// Converts these API totals into a domain [OrderHistoryTotals].
  OrderHistoryTotals toDomain() => OrderHistoryTotals(
    ordersPooled: ordersPooled,
    feesSavedInr: feesSavedInr.value,
  );
}

/// Maps [api.OrderHistoryPage] to domain [OrderHistoryPageData].
extension ApiOrderHistoryPageMapper on api.OrderHistoryPage {
  /// Converts this API page into a domain [OrderHistoryPageData].
  OrderHistoryPageData toDomain() => OrderHistoryPageData(
    items: [for (final item in items) item.toDomain()],
    totals: totals.toDomain(),
    nextBefore: nextBefore?.value,
  );
}

// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nearbae/features/intent/domain/intent.dart';

part 'order_history_entry.freezed.dart';

/// User's role in a completed pooled order.
enum OrderRole { host, joiner }

/// A single completed pooled order in the user's order history.
@freezed
abstract class OrderHistoryEntry with _$OrderHistoryEntry {
  /// Creates an [OrderHistoryEntry].
  const factory OrderHistoryEntry({
    required String id,
    required DateTime closedAt,
    required DeliveryPlatform platform,
    required int groupSize,
    required OrderRole role,
    required int cartValueInr,
    required int shareInr,
    required int feeSavedInr,
    required List<String> coMembers,
  }) = _OrderHistoryEntry;
}

/// Lifetime pooled order totals returned alongside a history page.
@freezed
abstract class OrderHistoryTotals with _$OrderHistoryTotals {
  /// Creates an [OrderHistoryTotals].
  const factory OrderHistoryTotals({
    required int ordersPooled,
    required int feesSavedInr,
  }) = _OrderHistoryTotals;
}

/// A cursor-paginated slice of the user's order history.
@freezed
abstract class OrderHistoryPageData with _$OrderHistoryPageData {
  /// Creates an [OrderHistoryPageData].
  const factory OrderHistoryPageData({
    required List<OrderHistoryEntry> items,
    required OrderHistoryTotals totals,
    String? nextBefore,
  }) = _OrderHistoryPageData;
}

import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/orders/domain/order_history_entry.dart';

/// Contract for fetching paginated past pooled orders.
abstract interface class OrdersRepository {
  /// Fetches a page of completed orders, newest first.
  Future<Result<OrderHistoryPageData, AppFailure>> listOrders({
    String? before,
    int? limit,
  });
}

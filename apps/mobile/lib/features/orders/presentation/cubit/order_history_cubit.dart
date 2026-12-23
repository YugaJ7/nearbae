// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/orders/domain/order_history_entry.dart';
import 'package:nearbae/features/orders/domain/orders_repository.dart';

part 'order_history_cubit.freezed.dart';

/// States emitted by [OrderHistoryCubit].
@freezed
sealed class OrderHistoryState with _$OrderHistoryState {
  /// Before [OrderHistoryCubit.load] starts.
  const factory OrderHistoryState.initial() = OrderHistoryInitial;

  /// Loading the initial page (renders skeleton rows).
  const factory OrderHistoryState.loading() = OrderHistoryLoading;

  /// User has no completed pooled orders yet.
  const factory OrderHistoryState.empty() = OrderHistoryEmpty;

  /// Order history page loaded, optionally with more pages available.
  const factory OrderHistoryState.loaded({
    required List<OrderHistoryEntry> items,
    required OrderHistoryTotals totals,
    String? nextBefore,
    @Default(false) bool isLoadingMore,
    AppFailure? loadMoreFailure,
  }) = OrderHistoryLoaded;

  /// Initial load failed due to no connectivity.
  const factory OrderHistoryState.offline() = OrderHistoryOffline;

  /// Initial load failed with a non-network error.
  const factory OrderHistoryState.error(AppFailure failure) = OrderHistoryError;
}

/// Manages the order history screen: initial load, skeleton/empty/offline/error
/// states, and cursor-based pagination.
@injectable
final class OrderHistoryCubit extends Cubit<OrderHistoryState> {
  /// Creates an [OrderHistoryCubit].
  OrderHistoryCubit(this._repository)
    : super(const OrderHistoryState.initial());

  /// Default number of orders requested per page.
  static const int defaultPageSize = 20;

  final OrdersRepository _repository;

  /// Loads the first page of completed orders.
  Future<void> load() async {
    emit(const OrderHistoryState.loading());

    final result = await _repository.listOrders(limit: defaultPageSize);
    if (isClosed) return;

    switch (result) {
      case Ok(:final value):
        if (value.items.isEmpty) {
          emit(const OrderHistoryState.empty());
        } else {
          emit(
            OrderHistoryState.loaded(
              items: value.items,
              totals: value.totals,
              nextBefore: value.nextBefore,
            ),
          );
        }
      case Err(:final error):
        if (error is NetworkFailure) {
          emit(const OrderHistoryState.offline());
        } else {
          emit(OrderHistoryState.error(error));
        }
    }
  }

  /// Loads the next page when [OrderHistoryLoaded.nextBefore] is present
  /// (droppable while already loading more).
  Future<void> loadMore() async {
    final current = state;
    if (current is! OrderHistoryLoaded ||
        current.isLoadingMore ||
        current.nextBefore == null) {
      return;
    }

    emit(current.copyWith(isLoadingMore: true, loadMoreFailure: null));

    final result = await _repository.listOrders(
      before: current.nextBefore,
      limit: defaultPageSize,
    );
    if (isClosed) return;

    switch (result) {
      case Ok(:final value):
        if (state case final OrderHistoryLoaded latest) {
          emit(
            latest.copyWith(
              items: [...latest.items, ...value.items],
              totals: value.totals,
              nextBefore: value.nextBefore,
              isLoadingMore: false,
            ),
          );
        }
      case Err(:final error):
        if (state case final OrderHistoryLoaded latest) {
          emit(latest.copyWith(isLoadingMore: false, loadMoreFailure: error));
        }
    }
  }
}

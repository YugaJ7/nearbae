import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/orders/domain/order_history_entry.dart';
import 'package:nearbae/features/orders/domain/orders_repository.dart';
import 'package:nearbae/features/orders/presentation/cubit/order_history_cubit.dart';

class _MockOrdersRepository extends Mock implements OrdersRepository;

OrderHistoryEntry _entry(String id) => OrderHistoryEntry(
  id: id,
  closedAt: DateTime.utc(2026, 12, 18, 12),
  platform: DeliveryPlatform.blinkit,
  groupSize: 3,
  role: OrderRole.joiner,
  cartValueInr: 250,
  shareInr: 120,
  feeSavedInr: 30,
  coMembers: const ['Riya'],
);

void main() {
  late _MockOrdersRepository repo;
  late OrderHistoryCubit cubit;

  setUp(() {
    repo = _MockOrdersRepository();
    cubit = OrderHistoryCubit(repo);
  });

  tearDown(() async {
    await cubit.close();
  });

  test('load emits empty when first page has no items', () async {
    when(() => repo.listOrders(limit: 20)).thenAnswer(
      (_) async => const Ok(
        OrderHistoryPageData(
          items: [],
          totals: OrderHistoryTotals(ordersPooled: 0, feesSavedInr: 0),
        ),
      ),
    );

    await cubit.load();
    expect(cubit.state, const OrderHistoryState.empty());
  });

  test(
    'load emits offline on NetworkFailure and error on other failure',
    () async {
      when(() => repo.listOrders(limit: 20))
          .thenAnswer((_) async => const Err(NetworkFailure()));
      await cubit.load();
      expect(cubit.state, const OrderHistoryState.offline());

      when(() => repo.listOrders(limit: 20))
          .thenAnswer((_) async => const Err(ServerUnavailableFailure()));
      await cubit.load();
      expect(
        cubit.state,
        const OrderHistoryState.error(ServerUnavailableFailure()),
      );
    },
  );

  test('loadMore appends items and is droppable while loading', () async {
    when(() => repo.listOrders(limit: 20)).thenAnswer(
      (_) async => Ok(
        OrderHistoryPageData(
          items: [_entry('ord-1')],
          totals: const OrderHistoryTotals(ordersPooled: 2, feesSavedInr: 55),
          nextBefore: 'cursor-1',
        ),
      ),
    );
    await cubit.load();
    verify(() => repo.listOrders(limit: 20)).called(1);

    final completer = Completer<Result<OrderHistoryPageData, AppFailure>>();
    when(() => repo.listOrders(before: 'cursor-1', limit: 20))
        .thenAnswer((_) => completer.future);

    final f1 = cubit.loadMore();
    final f2 = cubit.loadMore();
    expect((cubit.state as OrderHistoryLoaded).isLoadingMore, isTrue);

    completer.complete(
      Ok(
        OrderHistoryPageData(
          items: [_entry('ord-2')],
          totals: const OrderHistoryTotals(ordersPooled: 2, feesSavedInr: 55),
        ),
      ),
    );
    await Future.wait([f1, f2]);

    verify(() => repo.listOrders(before: 'cursor-1', limit: 20)).called(1);
    final loaded = cubit.state as OrderHistoryLoaded;
    expect(loaded.items.map((e) => e.id), ['ord-1', 'ord-2']);
    expect(loaded.nextBefore, isNull);
    expect(loaded.isLoadingMore, isFalse);

    // Calling loadMore when nextBefore is null is a no-op.
    await cubit.loadMore();
    verifyNever(() => repo.listOrders(before: any(named: 'before'), limit: 20));
  });

  test(
    'loadMore records loadMoreFailure without losing existing items',
    () async {
      when(() => repo.listOrders(limit: 20)).thenAnswer(
        (_) async => Ok(
          OrderHistoryPageData(
            items: [_entry('ord-1')],
            totals: const OrderHistoryTotals(ordersPooled: 2, feesSavedInr: 30),
            nextBefore: 'cursor-1',
          ),
        ),
      );
      await cubit.load();

      when(() => repo.listOrders(before: 'cursor-1', limit: 20))
          .thenAnswer((_) async => const Err(NetworkFailure()));

      await cubit.loadMore();
      final loaded = cubit.state as OrderHistoryLoaded;
      expect(loaded.items, hasLength(1));
      expect(loaded.isLoadingMore, isFalse);
      expect(loaded.loadMoreFailure, const NetworkFailure());
    },
  );
}

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/orders/domain/order_history_entry.dart';
import 'package:nearbae/features/orders/domain/orders_repository.dart';
import 'package:nearbae/features/orders/presentation/cubit/order_history_cubit.dart';
import 'package:nearbae/features/orders/presentation/pages/order_history_page.dart';

import '../../../helpers/golden_app.dart';

class _GoldenOrdersRepo extends Mock implements OrdersRepository;

void main() {
  group('Orders screen goldens', () {
    mobileScreenGoldenTest(
      'Order history page loaded',
      fileName: 'orders_history_loaded',
      scenarios: {
        'loaded': () {
          final repo = _GoldenOrdersRepo();
          when(() => repo.listOrders(limit: 20)).thenAnswer(
            (_) async => Ok(
              OrderHistoryPageData(
                items: [
                  OrderHistoryEntry(
                    id: 'ord-1',
                    closedAt: DateTime.utc(2026, 12, 18, 12),
                    platform: DeliveryPlatform.blinkit,
                    groupSize: 3,
                    role: OrderRole.joiner,
                    cartValueInr: 250,
                    shareInr: 120,
                    feeSavedInr: 30,
                    coMembers: const ['Riya'],
                  ),
                  OrderHistoryEntry(
                    id: 'ord-2',
                    closedAt: DateTime.utc(2026, 12, 17, 18),
                    platform: DeliveryPlatform.zepto,
                    groupSize: 2,
                    role: OrderRole.host,
                    cartValueInr: 180,
                    shareInr: 90,
                    feeSavedInr: 25,
                    coMembers: const ['Kunal'],
                  ),
                ],
                totals: const OrderHistoryTotals(
                  ordersPooled: 2,
                  feesSavedInr: 55,
                ),
              ),
            ),
          );
          final cubit = OrderHistoryCubit(repo);
          unawaited(cubit.load());
          return OrderHistoryPage(cubit: cubit);
        },
      },
    );
  });
}

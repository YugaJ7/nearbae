import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/orders/data/api_orders_repository.dart';
import 'package:nearbae/features/orders/data/orders_mapper.dart';
import 'package:nearbae/features/orders/domain/order_history_entry.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

class _MockMeClient extends Mock implements api.MeClient;

void main() {
  late _MockMeClient client;
  late ApiOrdersRepository repo;

  setUp(() {
    client = _MockMeClient();
    repo = ApiOrdersRepository.forTesting(client);
  });

  group('orders_mapper', () {
    test('maps OrderHistoryPage and items to domain', () {
      final apiPage = api.OrderHistoryPage(
        items: [
          api.OrderHistoryItem(
            id: const api.ObjectId('ord-1'),
            closedAt: DateTime.utc(2026, 12, 18, 12),
            platform: api.Platform.blinkit,
            origin: api.GroupOrigin.match,
            groupSize: 3,
            role: api.MemberRole.host,
            cartValueInr: const api.Inr(320),
            shareInr: const api.Inr(120),
            feeSavedInr: const api.Inr(30),
            coMembers: const ['Riya', 'Aman'],
          ),
        ],
        nextBefore: const api.Cursor('cursor-1'),
        totals: const api.OrderHistoryPageTotals(
          ordersPooled: 4,
          feesSavedInr: api.Inr(105),
        ),
      );

      final domain = apiPage.toDomain();
      expect(domain.nextBefore, 'cursor-1');
      expect(domain.totals.ordersPooled, 4);
      expect(domain.totals.feesSavedInr, 105);
      expect(domain.items, hasLength(1));

      final entry = domain.items.first;
      expect(entry.id, 'ord-1');
      expect(entry.platform, DeliveryPlatform.blinkit);
      expect(entry.role, OrderRole.host);
      expect(entry.groupSize, 3);
      expect(entry.cartValueInr, 320);
      expect(entry.shareInr, 120);
      expect(entry.feeSavedInr, 30);
      expect(entry.coMembers, ['Riya', 'Aman']);
    });
  });

  group('ApiOrdersRepository', () {
    test('listOrders forwards cursor and limit and maps result', () async {
      when(() => client.listMyOrders(before: 'c-1', limit: 20)).thenAnswer(
        (_) async => api.OrderHistoryPage(
          items: [
            api.OrderHistoryItem(
              id: const api.ObjectId('ord-2'),
              closedAt: DateTime.utc(2026, 12, 17, 18),
              platform: api.Platform.zepto,
              origin: api.GroupOrigin.run,
              groupSize: 2,
              role: api.MemberRole.joiner,
              cartValueInr: const api.Inr(200),
              shareInr: const api.Inr(90),
              feeSavedInr: const api.Inr(25),
              coMembers: const ['Kunal'],
            ),
          ],
          nextBefore: null,
          totals: const api.OrderHistoryPageTotals(
            ordersPooled: 1,
            feesSavedInr: api.Inr(25),
          ),
        ),
      );

      final result = await repo.listOrders(before: 'c-1', limit: 20);
      expect(result, isA<Ok<OrderHistoryPageData, AppFailure>>());
      final page = (result as Ok<OrderHistoryPageData, AppFailure>).value;
      expect(page.items.first.role, OrderRole.joiner);
      expect(page.nextBefore, isNull);
    });

    test('listOrders maps DioException to AppFailure', () async {
      when(() => client.listMyOrders(limit: 20)).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/v1/me/orders'),
          type: DioExceptionType.connectionError,
        ),
      );

      final result = await repo.listOrders(limit: 20);
      expect(
        result,
        const Err<OrderHistoryPageData, AppFailure>(NetworkFailure()),
      );
    });
  });
}

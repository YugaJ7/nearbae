import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/orders/domain/order_history_entry.dart';
import 'package:nearbae/features/orders/domain/orders_repository.dart';
import 'package:nearbae/features/orders/presentation/cubit/order_history_cubit.dart';
import 'package:nearbae/features/orders/presentation/pages/order_history_page.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

class _MockOrdersRepository extends Mock implements OrdersRepository;

OrderHistoryEntry _sampleOrder(String id, {String name = 'Riya M.'}) =>
    OrderHistoryEntry(
      id: id,
      closedAt: DateTime.utc(2026, 12, 18, 12),
      platform: DeliveryPlatform.blinkit,
      groupSize: 2,
      role: OrderRole.joiner,
      cartValueInr: 250,
      shareInr: 120,
      feeSavedInr: 30,
      coMembers: [name],
    );

void main() {
  late _MockOrdersRepository repo;

  setUp(() {
    repo = _MockOrdersRepository();
  });

  Widget wrap(OrderHistoryCubit cubit, {double textScale = 1.0}) {
    return MaterialApp(
      theme: NbTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: true,
          textScaler: TextScaler.linear(textScale),
        ),
        child: child!,
      ),
      home: OrderHistoryPage(cubit: cubit),
    );
  }

  testWidgets('renders skeleton while loading', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final completer = Completer<Result<OrderHistoryPageData, AppFailure>>();
    when(() => repo.listOrders(limit: 20)).thenAnswer((_) => completer.future);

    final cubit = OrderHistoryCubit(repo);
    addTearDown(cubit.close);
    unawaited(cubit.load());

    await tester.pumpWidget(wrap(cubit));
    await tester.pump();

    expect(find.byType(NbSkeleton), findsWidgets);
  });

  testWidgets('renders empty, offline, and error states with retry', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    // Empty
    when(() => repo.listOrders(limit: 20)).thenAnswer(
      (_) async => const Ok(
        OrderHistoryPageData(
          items: [],
          totals: OrderHistoryTotals(ordersPooled: 0, feesSavedInr: 0),
        ),
      ),
    );
    final emptyCubit = OrderHistoryCubit(repo);
    addTearDown(emptyCubit.close);
    await emptyCubit.load();
    await tester.pumpWidget(wrap(emptyCubit));
    await tester.pumpAndSettle();
    expect(find.text('Your pooled orders will show up here'), findsOneWidget);

    // Offline -> Retry -> Loaded
    when(() => repo.listOrders(limit: 20))
        .thenAnswer((_) async => const Err(NetworkFailure()));
    final offlineCubit = OrderHistoryCubit(repo);
    addTearDown(offlineCubit.close);
    await offlineCubit.load();
    await tester.pumpWidget(wrap(offlineCubit));
    await tester.pumpAndSettle();
    expect(find.text('No internet connection.'), findsOneWidget);

    when(() => repo.listOrders(limit: 20)).thenAnswer(
      (_) async => Ok(
        OrderHistoryPageData(
          items: [_sampleOrder('ord-1')],
          totals: const OrderHistoryTotals(ordersPooled: 1, feesSavedInr: 30),
        ),
      ),
    );
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.textContaining('With Riya M.'), findsOneWidget);

    // Error state
    when(() => repo.listOrders(limit: 20))
        .thenAnswer((_) async => const Err(ServerUnavailableFailure()));
    final errorCubit = OrderHistoryCubit(repo);
    addTearDown(errorCubit.close);
    await errorCubit.load();
    await tester.pumpWidget(wrap(errorCubit));
    await tester.pumpAndSettle();
    expect(find.text('Nearbae is waking up'), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('renders loaded orders without overflow at 1.3x on 360px', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    when(() => repo.listOrders(limit: 20)).thenAnswer(
      (_) async => Ok(
        OrderHistoryPageData(
          items: [
            _sampleOrder('ord-1'),
            _sampleOrder('ord-2', name: 'Kunal S.'),
          ],
          totals: const OrderHistoryTotals(ordersPooled: 2, feesSavedInr: 60),
        ),
      ),
    );

    final cubit = OrderHistoryCubit(repo);
    addTearDown(cubit.close);
    await cubit.load();

    await tester.pumpWidget(wrap(cubit, textScale: 1.3));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Saved ₹60'), findsOneWidget);
    expect(find.textContaining('With Riya M.'), findsOneWidget);
    expect(find.textContaining('With Kunal S.'), findsOneWidget);
  });
}

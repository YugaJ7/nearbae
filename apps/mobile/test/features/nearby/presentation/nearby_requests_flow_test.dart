import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/core/realtime/realtime_events.dart'
    hide IntentStatus, NearbyPerson;
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/intent/domain/intent_repository.dart';
import 'package:nearbae/features/intent/presentation/cubit/live_intent_cubit.dart';
import 'package:nearbae/features/nearby/domain/nearby_person.dart';
import 'package:nearbae/features/nearby/domain/nearby_repository.dart';
import 'package:nearbae/features/nearby/presentation/bloc/nearby_bloc.dart';
import 'package:nearbae/features/nearby/presentation/pages/nearby_page.dart';
import 'package:nearbae/features/requests/domain/join_request.dart';
import 'package:nearbae/features/requests/domain/requests_repository.dart';
import 'package:nearbae/features/requests/presentation/cubit/outgoing_requests_cubit.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

class _MockNearbyRepository extends Mock implements NearbyRepository;

class _MockIntentRepository extends Mock implements IntentRepository;

class _MockRequestsRepository extends Mock implements RequestsRepository;

class _MockRealtimeClient extends Mock implements RealtimeClient;

void setFallbackValues() {
  registerFallbackValue(const GeoPoint(lat: 12.9, lng: 77.6));
}

void main() {
  testWidgets('Ask button opens RequestSentSheet with countdown and Cancel', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    setFallbackValues();
    final now = DateTime.now().toUtc();
    final nearbyRepo = _MockNearbyRepository();
    final intentRepo = _MockIntentRepository();
    final requestsRepo = _MockRequestsRepository();
    final realtime = _MockRealtimeClient();

    when(() => realtime.nearbyChanged)
        .thenAnswer((_) => const Stream<NearbyChangedEvent>.empty());
    when(() => realtime.intentUpdated)
        .thenAnswer((_) => const Stream<IntentUpdatedEvent>.empty());
    when(() => realtime.requestIncoming)
        .thenAnswer((_) => const Stream<RequestIncomingEvent>.empty());
    when(() => realtime.requestUpdated)
        .thenAnswer((_) => const Stream<RequestUpdatedEvent>.empty());
    when(() => realtime.onConnected)
        .thenAnswer((_) => const Stream<void>.empty());
    when(() => realtime.connectionState)
        .thenAnswer((_) => const Stream<RealtimeConnectionState>.empty());
    when(() => realtime.currentState)
        .thenReturn(RealtimeConnectionState.connected);

    when(
      () => nearbyRepo.list(
        radiusM: any(named: 'radiusM'),
        at: any(named: 'at'),
      ),
    ).thenAnswer(
      (_) async => Ok([
        NearbyPerson(
          intentId: 'p1',
          userId: 'u1',
          firstName: 'Riya M.',
          mode: IntentMode.ordering,
          platform: DeliveryPlatform.blinkit,
          samePlatform: true,
          itemName: 'Milk & bread',
          amountInr: 95,
          distanceM: 28,
          ratingUp: 5,
          ratingDown: 0,
          freeDeliveryGapInr: 39,
          createdAt: now,
          expiresAt: now.add(const Duration(minutes: 30)),
        ),
      ]),
    );

    final request = JoinRequest(
      id: 'req-1',
      from: const RequestUser(
        id: 'me',
        name: 'You',
        ratingUp: 2,
        ratingDown: 0,
      ),
      to: const RequestUser(
        id: 'u1',
        name: 'Riya M.',
        ratingUp: 5,
        ratingDown: 0,
      ),
      fromMode: IntentMode.needItem,
      toMode: IntentMode.ordering,
      platform: DeliveryPlatform.blinkit,
      amountInr: 58,
      distanceM: 28,
      status: RequestStatus.pending,
      expiresAt: now.add(const Duration(seconds: 47)),
      createdAt: now,
    );

    when(() => requestsRepo.listPending(RequestDirection.outgoing))
        .thenAnswer((_) async => const Ok([]));
    when(() => requestsRepo.sendRequest('p1'))
        .thenAnswer((_) async => Ok(request));
    when(() => requestsRepo.cancelRequest('req-1')).thenAnswer(
      (_) async => Ok(request.copyWith(status: RequestStatus.cancelled)),
    );

    final nearbyBloc = NearbyBloc(nearbyRepo, intentRepo, realtime);
    final liveIntentCubit = LiveIntentCubit(intentRepo, realtime);
    final outgoingCubit = OutgoingRequestsCubit.forTesting(
      requestsRepo,
      realtime,
      now: () => now,
      periodicTimer: (_, _) => _FakeTimer(),
    );

    liveIntentCubit.setIntent(
      LiveIntent(
        id: 'intent-1',
        mode: IntentMode.needItem,
        platform: DeliveryPlatform.blinkit,
        itemName: 'Cold coffee',
        amountInr: 58,
        radiusM: RadiusM.m50,
        status: IntentStatus.active,
        renewCount: 0,
        expiresAt: now.add(const Duration(minutes: 24)),
        createdAt: now,
      ),
    );
    nearbyBloc.add(const NearbyEvent.started(intentId: 'intent-1'));

    final router = GoRouter(
      initialLocation: '/nearby',
      routes: [
        GoRoute(
          path: '/nearby',
          builder: (context, state) => MultiBlocProvider(
            providers: [
              BlocProvider<NearbyBloc>.value(value: nearbyBloc),
              BlocProvider<LiveIntentCubit>.value(value: liveIntentCubit),
              BlocProvider<OutgoingRequestsCubit>.value(value: outgoingCubit),
            ],
            child: NearbyPage(
              outgoingRequestsCubit: outgoingCubit,
              onPersonTap: (_) {},
              onCreateIntent: () {},
              onEditIntent: (_) {},
              onPostAgain: (_) {},
              onWaitInBackground: () {},
            ),
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(
        theme: NbTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        routerConfig: router,
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump();

    expect(nearbyBloc.state, isA<NearbyLoaded>());
    expect(find.byType(NearbyPage), findsOneWidget);
    expect(find.text('1 neighbour'), findsOneWidget);
    await tester.ensureVisible(find.text('Ask'));
    expect(find.text('Ask'), findsOneWidget);
    await tester.tap(find.text('Ask'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Request sent'), findsOneWidget);
    expect(find.text('00:47'), findsOneWidget);
    expect(find.text('Cancel request'), findsOneWidget);

    await tester.ensureVisible(find.text('Cancel request'));
    await tester.tap(find.text('Cancel request'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Request sent'), findsNothing);
    verify(() => requestsRepo.cancelRequest('req-1')).called(1);

    await outgoingCubit.close();
    // Their close() awaits root-zone subscription cancels, which never
    // complete under fake async; the synchronous part already cancels timers.
    unawaited(liveIntentCubit.close());
    unawaited(nearbyBloc.close());
    await tester.pump();
  });
}

class _FakeTimer implements Timer {
  @override
  void cancel() {}

  @override
  bool get isActive => true;

  @override
  int get tick => 0;
}

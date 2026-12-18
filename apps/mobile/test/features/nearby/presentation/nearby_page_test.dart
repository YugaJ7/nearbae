import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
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
import 'package:nearbae/features/nearby/presentation/nearby_formatters.dart';
import 'package:nearbae/features/nearby/presentation/pages/nearby_page.dart';
import 'package:nearbae/features/nearby/presentation/widgets/nearby_state_views.dart';
import 'package:nearbae/features/requests/domain/join_request.dart';
import 'package:nearbae/features/requests/domain/requests_repository.dart';
import 'package:nearbae/features/requests/presentation/cubit/outgoing_requests_cubit.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;
import 'package:nearbae_design_system/nearbae_design_system.dart';

class _MockNearbyRepository extends Mock implements NearbyRepository;

class _MockIntentRepository extends Mock implements IntentRepository;

class _MockRequestsRepository extends Mock implements RequestsRepository;

class _MockRealtimeClient extends Mock implements RealtimeClient;

final _now = DateTime.utc(2026, 12, 14, 18, 30);

LiveIntent _sampleIntent({IntentStatus status = IntentStatus.active}) =>
    LiveIntent(
      id: 'intent-1',
      platform: DeliveryPlatform.blinkit,
      cartValueInr: 58,
      freeDeliveryGapInr: 141,
      radiusM: RadiusM.m50,
      status: status,
      renewCount: 0,
      expiresAt: _now.add(const Duration(minutes: 24)),
      createdAt: _now,
    );

List<NearbyPerson> _samplePeople() => [
  NearbyPerson(
    kind: NearbyEntryKind.person,
    intentId: 'p1',
    userId: 'u1',
    firstName: 'Riya M.',
    platform: DeliveryPlatform.blinkit,
    cartValueInr: 95,
    freeDeliveryGapInr: 39,
    closesMyGap: false,
    distanceM: 28,
    ratingUp: 4,
    createdAt: _now,
    expiresAt: _now.add(const Duration(minutes: 30)),
  ),
];

Widget _wrapPage({
  required NearbyBloc nearbyBloc,
  required LiveIntentCubit liveIntentCubit,
  ValueChanged<NearbyPerson>? onPersonTap,
  VoidCallback? onCreateIntent,
  ValueChanged<LiveIntent>? onEditIntent,
  ValueChanged<LiveIntent>? onPostAgain,
  VoidCallback? onWaitInBackground,
}) {
  return MaterialApp(
    theme: NbTheme.light(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: true),
      child: child!,
    ),
    home: MultiBlocProvider(
      providers: [
        BlocProvider<NearbyBloc>.value(value: nearbyBloc),
        BlocProvider<LiveIntentCubit>.value(value: liveIntentCubit),
      ],
      child: NearbyPage(
        onPersonTap: onPersonTap ?? (_) {},
        onCreateIntent: onCreateIntent ?? () {},
        onEditIntent: onEditIntent ?? (_) {},
        onPostAgain: onPostAgain ?? (_) {},
        onWaitInBackground: onWaitInBackground ?? () {},
      ),
    ),
  );
}

void main() {
  setUpAll(() {
    registerFallbackValue(const GeoPoint(lat: 0, lng: 0));
  });

  late _MockNearbyRepository nearbyRepo;
  late _MockIntentRepository intentRepo;
  late _MockRealtimeClient realtime;
  late StreamController<NearbyChangedEvent> nearbyEvents;
  late StreamController<IntentUpdatedEvent> intentEvents;
  late StreamController<void> connectedEvents;
  late StreamController<RealtimeConnectionState> connectionStates;
  late NearbyBloc nearbyBloc;
  late LiveIntentCubit liveIntentCubit;

  setUp(() {
    nearbyRepo = _MockNearbyRepository();
    intentRepo = _MockIntentRepository();
    realtime = _MockRealtimeClient();
    nearbyEvents = StreamController<NearbyChangedEvent>.broadcast();
    intentEvents = StreamController<IntentUpdatedEvent>.broadcast();
    connectedEvents = StreamController<void>.broadcast();
    connectionStates = StreamController<RealtimeConnectionState>.broadcast();

    when(() => realtime.nearbyChanged).thenAnswer((_) => nearbyEvents.stream);
    when(() => realtime.intentUpdated).thenAnswer((_) => intentEvents.stream);
    when(() => realtime.onConnected).thenAnswer((_) => connectedEvents.stream);
    when(() => realtime.connectionState)
        .thenAnswer((_) => connectionStates.stream);
    when(() => realtime.currentState)
        .thenReturn(RealtimeConnectionState.connected);

    nearbyBloc = NearbyBloc.forTesting(
      nearbyRepo,
      intentRepo,
      realtime,
      oneShotTimer: (_, _) => Timer(Duration.zero, () {}),
      periodicTimer: (_, _) => Timer(Duration.zero, () {}),
    );
    liveIntentCubit = LiveIntentCubit.forTesting(
      intentRepo,
      realtime,
      now: () => _now,
      periodicTimer: (_, _) => Timer(Duration.zero, () {}),
    );
  });

  tearDown(() async {
    await nearbyBloc.close();
    await liveIntentCubit.close();
    await nearbyEvents.close();
    await intentEvents.close();
    await connectedEvents.close();
    await connectionStates.close();
  });

  testWidgets('renders loading skeleton for initial and loading states', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapPage(nearbyBloc: nearbyBloc, liveIntentCubit: liveIntentCubit),
    );
    await tester.pump();

    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
    expect(find.byType(NbSkeleton), findsNWidgets(3));
  });

  testWidgets(
    'renders loaded radar and list with ~N m and handles person tap',
    (tester) async {
      final people = _samplePeople();
      when(
        () => nearbyRepo.list(
          radiusM: any(named: 'radiusM'),
          at: any(named: 'at'),
        ),
      ).thenAnswer((_) async => Ok(people));

      liveIntentCubit.setIntent(_sampleIntent());

      NearbyPerson? tapped;
      await tester.pumpWidget(
        _wrapPage(
          nearbyBloc: nearbyBloc,
          liveIntentCubit: liveIntentCubit,
          onPersonTap: (p) => tapped = p,
        ),
      );
      nearbyBloc.add(const NearbyEvent.started(intentId: 'intent-1'));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();

      expect(nearbyBloc.state, isA<NearbyLoaded>());
      expect(find.text('Nearby'), findsOneWidget);
      expect(find.text('Within 50 m'), findsOneWidget);
      expect(find.byType(NbLiveIntentStrip), findsOneWidget);
      expect(find.byType(NbRadar), findsOneWidget);
      expect(find.text('1 neighbour'), findsOneWidget);
      expect(find.text('Best fit first'), findsOneWidget);
      expect(find.text('~28 m'), findsOneWidget);
      expect(find.text('Cart ₹95'), findsOneWidget);
      expect(find.text('₹39 to free delivery'), findsOneWidget);
      final personTile = tester.widget<NbNearbyPersonTile>(
        find.byType(NbNearbyPersonTile),
      );
      expect(personTile.isVerified, isFalse);

      final blipSemantics = tester.getSemantics(
        find.bySemanticsLabel('Riya M., ~28 m away'),
      );
      expect(blipSemantics.flagsCollection.isButton, isTrue);

      final rowFinder = find.bySemanticsLabel(
        'Riya M., ~28 m, Cart ₹95, ₹39 to free delivery',
      );
      expect(rowFinder, findsOneWidget);
      expect(tester.getSemantics(rowFinder).flagsCollection.isButton, isTrue);

      expect(
        find.bySemanticsLabel(RegExp('Live for 24 more min')),
        findsAtLeastNWidgets(1),
      );

      await tester.ensureVisible(find.byType(NbNearbyPersonTile));
      await tester.tap(find.byType(NbNearbyPersonTile));
      expect(tapped, people.first);
    },
  );

  testWidgets('renders scanning state and wires Wait in background', (
    tester,
  ) async {
    when(
      () => nearbyRepo.list(
        radiusM: any(named: 'radiusM'),
        at: any(named: 'at'),
      ),
    ).thenAnswer((_) async => const Ok([]));

    nearbyBloc.add(
      const NearbyEvent.started(
        intentId: 'intent-1',
        initialRadius: RadiusM.m100,
      ),
    );
    var waited = false;

    await tester.pumpWidget(
      _wrapPage(
        nearbyBloc: nearbyBloc,
        liveIntentCubit: liveIntentCubit,
        onWaitInBackground: () => waited = true,
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    await tester.pump();

    expect(find.text('Looking within 100 m…'), findsOneWidget);
    expect(find.text('Widening automatically'), findsOneWidget);
    final waitFinder = find.bySemanticsLabel('Wait in background');
    expect(waitFinder, findsOneWidget);
    expect(tester.getSemantics(waitFinder).flagsCollection.isButton, isTrue);
    await tester.tap(waitFinder);
    expect(waited, isTrue);
  });

  testWidgets('renders nobodyNearby and wires Wait in background + Try again', (
    tester,
  ) async {
    when(
      () => nearbyRepo.list(
        radiusM: any(named: 'radiusM'),
        at: any(named: 'at'),
      ),
    ).thenAnswer((_) async => const Ok([]));

    nearbyBloc.add(
      const NearbyEvent.started(
        intentId: 'intent-1',
        initialRadius: RadiusM.m500,
      ),
    );
    var waited = false;

    await tester.pumpWidget(
      _wrapPage(
        nearbyBloc: nearbyBloc,
        liveIntentCubit: liveIntentCubit,
        onWaitInBackground: () => waited = true,
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(find.text('Nobody nearby right now'), findsOneWidget);
    await tester.ensureVisible(find.text('Wait in background'));
    await tester.tap(find.text('Wait in background'));
    expect(waited, isTrue);

    await tester.ensureVisible(find.text('Try again'));
    await tester.tap(find.text('Try again'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
    verify(
      () => nearbyRepo.list(
        radiusM: any(named: 'radiusM'),
        at: any(named: 'at'),
      ),
    ).called(2);
  });

  testWidgets('renders intentRequired and calls onCreateIntent', (
    tester,
  ) async {
    when(
      () => nearbyRepo.list(
        radiusM: any(named: 'radiusM'),
        at: any(named: 'at'),
      ),
    ).thenAnswer(
      (_) async =>
          const Err(ApiFailure(statusCode: 400, code: 'INTENT_REQUIRED')),
    );
    nearbyBloc.add(const NearbyEvent.started(intentId: 'intent-1'));
    var created = false;

    await tester.pumpWidget(
      _wrapPage(
        nearbyBloc: nearbyBloc,
        liveIntentCubit: liveIntentCubit,
        onCreateIntent: () => created = true,
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(find.text('Post what you need first'), findsOneWidget);
    await tester.tap(find.text('What do you need?'));
    expect(created, isTrue);
  });

  testWidgets('renders intent expired state and wires Post again + CTA', (
    tester,
  ) async {
    final expired = _sampleIntent(status: IntentStatus.expired);
    liveIntentCubit.setIntent(expired);
    LiveIntent? postedAgain;
    var created = false;

    await tester.pumpWidget(
      _wrapPage(
        nearbyBloc: nearbyBloc,
        liveIntentCubit: liveIntentCubit,
        onPostAgain: (prev) => postedAgain = prev,
        onCreateIntent: () => created = true,
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(find.text('Your post expired'), findsOneWidget);
    await tester.tap(find.text('Post again'));
    expect(postedAgain, expired);

    await tester.tap(find.text('What do you need?'));
    expect(created, isTrue);
  });

  testWidgets('renders intent cancelled and matched ended states', (
    tester,
  ) async {
    liveIntentCubit.setIntent(_sampleIntent(status: IntentStatus.cancelled));
    var created = false;

    await tester.pumpWidget(
      _wrapPage(
        nearbyBloc: nearbyBloc,
        liveIntentCubit: liveIntentCubit,
        onCreateIntent: () => created = true,
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(find.text('Your post ended'), findsOneWidget);
    await tester.tap(find.text('What do you need?'));
    expect(created, isTrue);

    liveIntentCubit.setIntent(_sampleIntent(status: IntentStatus.matched));
    await tester.pumpAndSettle();
    expect(find.text('You’re matched!'), findsOneWidget);
  });

  testWidgets('renders offline, serverWaking, blocked and failure states', (
    tester,
  ) async {
    for (final (failure, expectedTitle, expectedBody) in [
      (
        const NetworkFailure(),
        'No internet connection',
        'Check your connection and try again.',
      ),
      (
        const ServerUnavailableFailure(),
        'Nearbae is waking up',
        'Nearbae is waking up. This can take up to a minute.',
      ),
      (
        const ApiFailure(statusCode: 409, code: 'INTENT_NOT_ACTIVE'),
        'Can’t open Nearby right now',
        'This post is no longer active.',
      ),
      (
        const ApiFailure(statusCode: 409, code: 'ALREADY_IN_GROUP'),
        'Can’t open Nearby right now',
        'You’re already in an active group.',
      ),
      (
        const ApiFailure(statusCode: 403, code: 'LEGAL_ACCEPTANCE_REQUIRED'),
        'Can’t open Nearby right now',
        'Please accept the Terms and Privacy Policy to continue.',
      ),
      (
        const ApiFailure(statusCode: 403, code: 'ONBOARDING_INCOMPLETE'),
        'Can’t open Nearby right now',
        'Finish setting up your profile first.',
      ),
      (
        const UnknownFailure(),
        'Can’t open Nearby right now',
        'Something went wrong. Please try again.',
      ),
    ]) {
      when(
        () => nearbyRepo.list(
          radiusM: any(named: 'radiusM'),
          at: any(named: 'at'),
        ),
      ).thenAnswer((_) async => Err(failure));
      nearbyBloc.add(const NearbyEvent.started(intentId: 'intent-1'));

      await tester.pumpWidget(
        _wrapPage(nearbyBloc: nearbyBloc, liveIntentCubit: liveIntentCubit),
      );
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();
      expect(find.text(expectedTitle), findsOneWidget);
      expect(find.text(expectedBody), findsOneWidget);
    }
  });

  testWidgets('keeps active strip in offline, serverWaking and failure states '
      'and shows actionFailure snackbar', (tester) async {
    liveIntentCubit.setIntent(_sampleIntent());

    for (final failure in [
      const NetworkFailure(),
      const ServerUnavailableFailure(),
      const UnknownFailure(),
    ]) {
      when(
        () => nearbyRepo.list(
          radiusM: any(named: 'radiusM'),
          at: any(named: 'at'),
        ),
      ).thenAnswer((_) async => Err(failure));
      nearbyBloc.add(const NearbyEvent.started(intentId: 'intent-1'));

      await tester.pumpWidget(
        _wrapPage(nearbyBloc: nearbyBloc, liveIntentCubit: liveIntentCubit),
      );
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();

      expect(find.byType(NbLiveIntentStrip), findsOneWidget);
    }

    when(() => intentRepo.stop(any()))
        .thenAnswer((_) async => const Err(NetworkFailure()));
    await liveIntentCubit.stop();
    await tester.pump();
    await tester.pump();
    expect(find.text('No internet connection.'), findsOneWidget);
  });

  test('nearby_formatters formatRetryAfter and formatAvatarInitial', () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));

    expect(formatRetryAfter(l10n, 25), 'Try again in 25 s');
    expect(formatRetryAfter(l10n, 60), 'Try again in 1 min');
    expect(formatRetryAfter(l10n, 61), 'Try again in 2 min');

    expect(formatAvatarInitial('Riya M.'), 'R');
    expect(formatAvatarInitial('  kunal '), 'K');
    expect(formatAvatarInitial('   '), '?');
  });

  testWidgets(
    'shows NearbyRequestEndedView when showRequestEnded is true and returns '
    'to results on Back to Nearby',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final requestsRepo = _MockRequestsRepository();
      final requestUpdated = StreamController<RequestUpdatedEvent>.broadcast();
      addTearDown(requestUpdated.close);

      when(() => realtime.requestUpdated)
          .thenAnswer((_) => requestUpdated.stream);
      when(() => realtime.requestIncoming)
          .thenAnswer((_) => const Stream<RequestIncomingEvent>.empty());
      when(() => requestsRepo.listPending(RequestDirection.outgoing))
          .thenAnswer((_) async => const Ok([]));
      when(() => requestsRepo.sendRequest('p1')).thenAnswer(
        (_) async => Ok(
          JoinRequest(
            id: 'req-1',
            from: const RequestUser(
              id: 'me',
              name: 'You',
              ratingUp: 1,
              ratingDown: 0,
            ),
            to: const RequestUser(
              id: 'u1',
              name: 'Riya M.',
              ratingUp: 4,
              ratingDown: 0,
            ),
            platform: DeliveryPlatform.blinkit,
            fromCartValueInr: 58,
            fromGapInr: 141,
            distanceM: 28,
            status: RequestStatus.pending,
            expiresAt: _now.add(const Duration(seconds: 60)),
            createdAt: _now,
          ),
        ),
      );
      when(
        () => nearbyRepo.list(
          radiusM: any(named: 'radiusM'),
          at: any(named: 'at'),
        ),
      ).thenAnswer((_) async => Ok(_samplePeople()));

      final outgoingCubit = OutgoingRequestsCubit.forTesting(
        requestsRepo,
        realtime,
        now: () => _now,
        periodicTimer: (_, _) => Timer(Duration.zero, () {}),
      );
      addTearDown(outgoingCubit.close);

      liveIntentCubit.setIntent(_sampleIntent());
      nearbyBloc.add(const NearbyEvent.started(intentId: 'intent-1'));

      await tester.pumpWidget(
        MaterialApp(
          theme: NbTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: MultiBlocProvider(
            providers: [
              BlocProvider<NearbyBloc>.value(value: nearbyBloc),
              BlocProvider<LiveIntentCubit>.value(value: liveIntentCubit),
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
      );
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();

      await outgoingCubit.ask('p1');
      await tester.pump();
      // Close the request-sent bottom sheet before triggering decline.
      outgoingCubit.dismissSheet();
      await tester.pumpAndSettle();

      requestUpdated.add(
        RequestUpdatedEvent(
          eventId: 'e-dec',
          v: api.RtEnvelopeV.field1,
          sentAt: _now,
          data: const api.RtRequestUpdated(
            requestId: api.ObjectId('req-1'),
            status: api.RtRequestUpdatedStatus.declined,
            counterpart: api.RtCounterpart(
              id: api.ObjectId('u1'),
              name: 'Riya M.',
            ),
          ),
        ),
      );
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();

      expect(find.byType(NearbyRequestEndedView), findsOneWidget);
      expect(find.byType(NbRadar), findsNothing);
      expect(find.byType(NbMapBackdrop), findsOneWidget);
      expect(find.text('You'), findsOneWidget);
      expect(find.text('Within 50 m'), findsOneWidget);
      expect(
        find.text('Request ended. Still searching nearby…'),
        findsOneWidget,
      );
      expect(find.text('Looking for the next order'), findsOneWidget);
      expect(find.text('Back to Nearby'), findsOneWidget);

      await tester.ensureVisible(find.text('Back to Nearby'));
      await tester.tap(find.text('Back to Nearby'));
      await tester.pumpAndSettle();

      expect(outgoingCubit.state.showRequestEnded, isFalse);
      expect(find.byType(NearbyRequestEndedView), findsNothing);
    },
  );

  testWidgets('shows radar card in scanning and nobody-nearby states', (
    tester,
  ) async {
    when(
      () => nearbyRepo.list(
        radiusM: any(named: 'radiusM'),
        at: any(named: 'at'),
      ),
    ).thenAnswer((_) async => const Ok([]));

    nearbyBloc.add(
      const NearbyEvent.started(
        intentId: 'intent-1',
        initialRadius: RadiusM.m100,
      ),
    );

    await tester.pumpWidget(
      _wrapPage(nearbyBloc: nearbyBloc, liveIntentCubit: liveIntentCubit),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    await tester.pump();

    expect(find.byType(NearbyScanningView), findsOneWidget);
    expect(find.byType(NbRadar), findsOneWidget);

    nearbyBloc.add(
      const NearbyEvent.started(
        intentId: 'intent-1',
        initialRadius: RadiusM.m500,
      ),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    await tester.pump();

    expect(find.byType(NearbyNobodyNearbyView), findsOneWidget);
    expect(find.byType(NbRadar), findsOneWidget);
  });

  testWidgets(
    'renders group entry on radar and list with Join and closes-gap badge',
    (tester) async {
      final groupEntry = NearbyPerson(
        kind: NearbyEntryKind.group,
        intentId: 'g1',
        platform: DeliveryPlatform.blinkit,
        cartValueInr: 110,
        freeDeliveryGapInr: 0,
        closesMyGap: true,
        distanceM: 35,
        groupId: 'grp-1',
        memberCount: 3,
        memberFirstNames: const ['Riya', 'Kunal', 'Neha'],
        createdAt: _now,
        expiresAt: _now.add(const Duration(minutes: 30)),
      );
      when(
        () => nearbyRepo.list(
          radiusM: any(named: 'radiusM'),
          at: any(named: 'at'),
        ),
      ).thenAnswer((_) async => Ok([groupEntry]));

      NearbyPerson? tapped;
      nearbyBloc.add(const NearbyEvent.started(intentId: 'intent-1'));
      liveIntentCubit.setIntent(_sampleIntent());

      await tester.pumpWidget(
        _wrapPage(
          nearbyBloc: nearbyBloc,
          liveIntentCubit: liveIntentCubit,
          onPersonTap: (p) => tapped = p,
        ),
      );
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();

      expect(find.text('Riya + 2'), findsNWidgets(2)); // radar blip + list row
      expect(find.text('Cart ₹110'), findsOneWidget);
      expect(find.text('3 people in group · Cart ₹110'), findsOneWidget);
      expect(find.text('Free delivery reached'), findsOneWidget);
      expect(find.text('CLOSES YOUR GAP'), findsOneWidget);
      expect(find.text('Join'), findsOneWidget);

      await tester.ensureVisible(find.text('Join'));
      await tester.tap(find.text('Join'));
      expect(tapped, groupEntry);
    },
  );
}

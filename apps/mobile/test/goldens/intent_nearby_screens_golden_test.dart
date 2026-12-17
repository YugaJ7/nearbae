import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/core/realtime/realtime_events.dart'
    hide IntentStatus, NearbyPerson;
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/intent/domain/intent_repository.dart';
import 'package:nearbae/features/intent/presentation/cubit/intent_sheet_cubit.dart';
import 'package:nearbae/features/intent/presentation/cubit/live_intent_cubit.dart';
import 'package:nearbae/features/intent/presentation/pages/intent_sheet.dart';
import 'package:nearbae/features/location/domain/location_fix.dart';
import 'package:nearbae/features/location/domain/location_service.dart';
import 'package:nearbae/features/location/domain/saved_location.dart';
import 'package:nearbae/features/nearby/domain/nearby_person.dart';
import 'package:nearbae/features/nearby/domain/nearby_repository.dart';
import 'package:nearbae/features/nearby/presentation/bloc/nearby_bloc.dart';
import 'package:nearbae/features/nearby/presentation/pages/nearby_page.dart';
import 'package:nearbae/features/nearby/presentation/widgets/nearby_state_views.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

import '../helpers/golden_app.dart';

class _GoldenIntentRepo extends Mock implements IntentRepository;

class _GoldenLocationService extends Mock implements LocationService;

class _GoldenNearbyRepo extends Mock implements NearbyRepository;

class _GoldenRealtimeClient extends Mock implements RealtimeClient;

void _noop() {}
void _noopIntent(LiveIntent _) {}
void _noopPerson(NearbyPerson _) {}

final _now = DateTime.utc(2026, 12, 14, 18, 30);

LiveIntent _sampleIntent({IntentStatus status = IntentStatus.active}) =>
    LiveIntent(
      id: 'intent-1',
      mode: IntentMode.needItem,
      platform: DeliveryPlatform.blinkit,
      itemName: 'Cold coffee',
      amountInr: 58,
      radiusM: RadiusM.m50,
      status: status,
      renewCount: 0,
      expiresAt: _now.add(const Duration(minutes: 24)),
      createdAt: _now,
    );

List<NearbyPerson> _samplePeople() => [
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
    createdAt: _now,
    expiresAt: _now.add(const Duration(minutes: 30)),
  ),
  NearbyPerson(
    intentId: 'p2',
    userId: 'u2',
    firstName: 'Kunal S.',
    mode: IntentMode.ordering,
    platform: DeliveryPlatform.zepto,
    samePlatform: false,
    itemName: 'Snacks',
    amountInr: 120,
    distanceM: 42,
    ratingUp: 3,
    ratingDown: 0,
    freeDeliveryGapInr: 52,
    createdAt: _now,
    expiresAt: _now.add(const Duration(minutes: 30)),
  ),
];

Widget _buildIntentSheetEditing() {
  final repo = _GoldenIntentRepo();
  final loc = _GoldenLocationService();
  final cubit = IntentSheetCubit.forTesting(repo, loc)
    ..setItemName('Cold coffee')
    ..setAmountInr(58)
    ..setLandmark('Main gate');
  return Scaffold(
    body: BlocProvider<IntentSheetCubit>.value(
      value: cubit,
      child: const IntentSheet(onClose: _noop),
    ),
  );
}

Widget _buildIntentSheetFallback() {
  final repo = _GoldenIntentRepo();
  final loc = _GoldenLocationService();
  when(loc.currentFix).thenAnswer((_) async => const LocationTimeout());
  final cubit = IntentSheetCubit.forTesting(repo, loc)
    ..initForCreate(
      savedLocation: SavedLocation(
        point: const GeoPoint(lat: 28.6, lng: 77.3),
        savedAt: _now,
        landmark: 'Hostel C gate',
      ),
    )
    ..setItemName('Cold coffee')
    ..setAmountInr(58);
  unawaited(cubit.submit());
  return Scaffold(
    body: BlocProvider<IntentSheetCubit>.value(
      value: cubit,
      child: const IntentSheet(onClose: _noop),
    ),
  );
}

Widget _buildIntentSheetThrottled() {
  final repo = _GoldenIntentRepo();
  final loc = _GoldenLocationService();
  when(loc.currentFix).thenAnswer(
    (_) async => const LocationFixed(GeoPoint(lat: 28.6, lng: 77.3)),
  );
  when(() => repo.create(any())).thenAnswer(
    (_) async => const Err(
      ApiFailure(
        statusCode: 429,
        code: 'THROTTLED',
        details: {'retryAfterS': 25},
      ),
    ),
  );
  final cubit = IntentSheetCubit.forTesting(repo, loc)
    ..setItemName('Cold coffee')
    ..setAmountInr(58);
  unawaited(cubit.submit());
  return Scaffold(
    body: BlocProvider<IntentSheetCubit>.value(
      value: cubit,
      child: const IntentSheet(onClose: _noop),
    ),
  );
}

Widget _buildNearbyScenario({
  required Result<List<NearbyPerson>, AppFailure> listResult,
  RadiusM initialRadius = RadiusM.m50,
  LiveIntent? activeIntent,
}) {
  final nearbyRepo = _GoldenNearbyRepo();
  final intentRepo = _GoldenIntentRepo();
  final realtime = _GoldenRealtimeClient();

  when(() => realtime.nearbyChanged)
      .thenAnswer((_) => const Stream<NearbyChangedEvent>.empty());
  when(() => realtime.intentUpdated)
      .thenAnswer((_) => const Stream<IntentUpdatedEvent>.empty());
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
  ).thenAnswer((_) async => listResult);

  final nearbyBloc =
      NearbyBloc.forTesting(
        nearbyRepo,
        intentRepo,
        realtime,
        oneShotTimer: (_, _) => Timer(Duration.zero, () {}),
        periodicTimer: (_, _) => Timer(Duration.zero, () {}),
      )..add(
        NearbyEvent.started(intentId: 'intent-1', initialRadius: initialRadius),
      );

  final liveCubit = LiveIntentCubit.forTesting(
    intentRepo,
    realtime,
    now: () => _now,
    periodicTimer: (_, _) => Timer(Duration.zero, () {}),
  );
  if (activeIntent != null) {
    liveCubit.setIntent(activeIntent);
  }

  return MultiBlocProvider(
    providers: [
      BlocProvider<NearbyBloc>.value(value: nearbyBloc),
      BlocProvider<LiveIntentCubit>.value(value: liveCubit),
    ],
    child: const NearbyPage(
      onPersonTap: _noopPerson,
      onCreateIntent: _noop,
      onEditIntent: _noopIntent,
      onPostAgain: _noopIntent,
      onWaitInBackground: _noop,
    ),
  );
}

Future<void> _pumpAsyncBlocAndSettle(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() {
    registerFallbackValue(const GeoPoint(lat: 0, lng: 0));
    registerFallbackValue(
      const IntentDraft(
        mode: IntentMode.needItem,
        platform: DeliveryPlatform.blinkit,
        itemName: 'x',
        amountInr: 10,
        radiusM: RadiusM.m50,
        location: GeoPoint(lat: 0, lng: 0),
      ),
    );
  });

  mobileScreenGoldenTest(
    'IntentSheet',
    fileName: 'intent_sheet',
    pumpBeforeTest: _pumpAsyncBlocAndSettle,
    scenarios: {
      'editing': _buildIntentSheetEditing,
      'fallback_offered': _buildIntentSheetFallback,
      'throttled': _buildIntentSheetThrottled,
    },
  );

  final activeIntent = _sampleIntent();

  mobileScreenGoldenTest(
    'NearbyPage',
    fileName: 'nearby_page',
    pumpBeforeTest: _pumpAsyncBlocAndSettle,
    scenarios: {
      'loaded': () => _buildNearbyScenario(
        listResult: Ok(_samplePeople()),
        activeIntent: activeIntent,
      ),
      'scanning': () => _buildNearbyScenario(
        listResult: const Ok([]),
        activeIntent: activeIntent,
      ),
      'nobody_nearby': () => _buildNearbyScenario(
        listResult: const Ok([]),
        initialRadius: RadiusM.m500,
        activeIntent: activeIntent,
      ),
      'intent_expired': () => _buildNearbyScenario(
        listResult: const Ok([]),
        activeIntent: _sampleIntent(status: IntentStatus.expired),
      ),
      'offline': () =>
          _buildNearbyScenario(listResult: const Err(NetworkFailure())),
      'server_waking': () => _buildNearbyScenario(
        listResult: const Err(ServerUnavailableFailure()),
      ),
      'request_ended': () => ScreenScaffold(
        header: Row(
          children: [
            Expanded(
              child: Text('Nearby', style: NbTypography.standard.displayScreen),
            ),
            const SizedBox(width: NbSpacing.sm),
            const NbChip(
              label: 'Within 50 m',
              isSelected: true,
              onSelected: _noop,
            ),
          ],
        ),
        body: const NearbyRequestEndedView(radiusM: RadiusM.m50, onBack: _noop),
      ),
    },
  );
}

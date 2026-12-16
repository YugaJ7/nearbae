import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/config/app_env.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/core/l10n/l10n.dart';
import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/core/realtime/realtime_events.dart' hide IntentStatus;
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae/features/dev/data/dev_seed_repository.dart';
import 'package:nearbae/features/dev/domain/location_override.dart';
import 'package:nearbae/features/dev/presentation/cubit/dev_menu_cubit.dart';
import 'package:nearbae/features/dev/presentation/pages/dev_menu_page.dart';
import 'package:nearbae/features/dev/presentation/pages/dev_state_gallery_page.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/intent/domain/intent_repository.dart';
import 'package:nearbae/features/intent/presentation/cubit/intent_sheet_cubit.dart';
import 'package:nearbae/features/location/domain/location_fix.dart';
import 'package:nearbae/features/location/domain/location_service.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;
import 'package:nearbae_design_system/nearbae_design_system.dart';

class _MockRealtimeClient extends Mock implements RealtimeClient;

class _MockLocationService extends Mock implements LocationService;

class _MockDevClient extends Mock implements api.DevClient;

class _MockIntentRepository extends Mock implements IntentRepository;

const _env = AppEnv(
  apiBaseUrl: 'http://localhost:3000',
  socketUrl: 'http://localhost:3000',
  webBaseUrl: 'https://nearbae-in.web.app',
  firebaseAuthDomain: 'nearbae.firebaseapp.com',
  googleServerClientId: 'client-id',
  enableDevTools: true,
);

void main() {
  late _MockRealtimeClient realtimeClient;
  late _MockLocationService locationService;
  late _MockDevClient devClient;
  late LocationOverride locationOverride;
  late StreamController<RealtimeConnectionState> connController;
  late DevMenuCubit cubit;

  setUpAll(() {
    registerFallbackValue(const GeoPoint(lat: 0, lng: 0));
    registerFallbackValue(const api.DevSeedRequest(lat: 0, lng: 0, count: 5));
    registerFallbackValue(
      const IntentDraft(
        mode: IntentMode.needItem,
        platform: DeliveryPlatform.blinkit,
        itemName: 'Coffee',
        amountInr: 50,
        location: GeoPoint(lat: 12.9716, lng: 77.5946),
        radiusM: RadiusM.m50,
      ),
    );
  });

  setUp(() {
    realtimeClient = _MockRealtimeClient();
    locationService = _MockLocationService();
    devClient = _MockDevClient();
    locationOverride = LocationOverride();
    connController = StreamController<RealtimeConnectionState>.broadcast();

    when(() => realtimeClient.currentState)
        .thenReturn(RealtimeConnectionState.connected);
    when(() => realtimeClient.connectionState)
        .thenAnswer((_) => connController.stream);

    cubit = DevMenuCubit(
      _env,
      realtimeClient,
      locationOverride,
      locationService,
      DevSeedRepository.forTesting(devClient),
    );
  });

  tearDown(() async {
    await cubit.close();
    await connController.close();
  });

  Widget buildSubject() {
    return BlocProvider<DevMenuCubit>.value(
      value: cubit,
      child: MaterialApp(
        theme: NbTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const DevMenuPage(),
      ),
    );
  }

  test('LocationOverride sets rounded coordinates and omits from toString', () {
    expect(locationOverride.isActive, isFalse);
    locationOverride.set(const GeoPoint(lat: 12.9716123, lng: 77.5946123));
    expect(locationOverride.isActive, isTrue);
    expect(locationOverride.current?.lat, 12.9716);
    expect(locationOverride.toString(), isNot(contains('12.9716')));
    locationOverride.clear();
    expect(locationOverride.isActive, isFalse);
  });

  test(
    'IntentSheetCubit uses LocationOverride instead of GPS when set',
    () async {
      final intentRepo = _MockIntentRepository();
      final now = DateTime.now().toUtc();
      when(() => intentRepo.create(any())).thenAnswer(
        (_) async => Ok(
          LiveIntent(
            id: 'i1',
            mode: IntentMode.needItem,
            platform: DeliveryPlatform.blinkit,
            itemName: 'Coffee',
            amountInr: 50,
            radiusM: RadiusM.m50,
            status: IntentStatus.active,
            renewCount: 0,
            expiresAt: now.add(const Duration(minutes: 30)),
            createdAt: now,
          ),
        ),
      );
      locationOverride.set(const GeoPoint(lat: 12.9716, lng: 77.5946));
      final sheetCubit =
          IntentSheetCubit(intentRepo, locationService, locationOverride)
            ..setItemName('Coffee')
            ..setAmountInr(50);

      await sheetCubit.submit();
      verifyNever(() => locationService.currentFix());
      verify(() => intentRepo.create(any())).called(1);
      await sheetCubit.close();
    },
  );

  testWidgets('DevMenuPage shows API URL, socket status, and seed actions', (
    tester,
  ) async {
    when(() => locationService.currentFix()).thenAnswer(
      (_) async => const LocationFixed(GeoPoint(lat: 12.9716, lng: 77.5946)),
    );
    when(() => devClient.devSeed(body: any(named: 'body'))).thenAnswer(
      (_) async => api.DevSeedResponse(
        userIds: List<api.ObjectId>.generate(5, (i) => api.ObjectId('u$i')),
        intentIds: List<api.ObjectId>.generate(5, (i) => api.ObjectId('i$i')),
      ),
    );
    when(() => devClient.devSeedClear()).thenAnswer((_) async {});

    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.text('http://localhost:3000'), findsOneWidget);
    expect(find.text('Connected'), findsOneWidget);

    final seedButton = find.text('Seed 5 people around me');
    await tester.ensureVisible(seedButton);
    await tester.tap(seedButton);
    await tester.pumpAndSettle();
    expect(find.text('Seeded 5 people nearby'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    final clearButton = find.text('Clear seed');
    await tester.ensureVisible(clearButton);
    await tester.tap(clearButton);
    await tester.pumpAndSettle();
    expect(find.text('Cleared seeded people'), findsOneWidget);
  });

  testWidgets('DevMenuPage shows 403 message when seed returns forbidden', (
    tester,
  ) async {
    locationOverride.set(const GeoPoint(lat: 12.9716, lng: 77.5946));
    when(() => devClient.devSeed(body: any(named: 'body'))).thenThrow(
      DioException(
        requestOptions: RequestOptions(path: '/v1/dev/seed'),
        response: Response<Map<String, Object?>>(
          requestOptions: RequestOptions(path: '/v1/dev/seed'),
          statusCode: 403,
          data: const <String, Object?>{
            'error': <String, Object?>{
              'code': 'FORBIDDEN',
              'message': 'Forbidden',
            },
          },
        ),
        type: DioExceptionType.badResponse,
      ),
    );

    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    final seedButton = find.text('Seed 5 people around me');
    await tester.ensureVisible(seedButton);
    await tester.tap(seedButton);
    await tester.pumpAndSettle();

    expect(
      find.text('Needs admin + ENABLE_DEV_ROUTES on a local server'),
      findsOneWidget,
    );
  });

  testWidgets('DevMenuPage opens DevStateGalleryPage', (tester) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Nearby & intent state gallery'));
    await tester.pumpAndSettle();

    expect(find.byType(DevStateGalleryPage), findsOneWidget);
    expect(find.text('Loaded (6 fake people)'), findsOneWidget);
    expect(find.text('Editing'), findsOneWidget);
  });
}

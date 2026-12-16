import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/intent/domain/intent_repository.dart';
import 'package:nearbae/features/intent/presentation/cubit/intent_sheet_cubit.dart';
import 'package:nearbae/features/location/domain/location_fix.dart';
import 'package:nearbae/features/location/domain/location_service.dart';
import 'package:nearbae/features/location/domain/saved_location.dart';

class _MockIntentRepository extends Mock implements IntentRepository;

class _MockLocationService extends Mock implements LocationService;

const _freshPoint = GeoPoint(lat: 28.6331, lng: 77.4466);
const _savedPoint = GeoPoint(lat: 28.63, lng: 77.44);

final _savedLocation = SavedLocation(
  point: _savedPoint,
  landmark: 'Main Gate',
  savedAt: DateTime.utc(2026, 12, 14, 9),
);

final _liveIntent = LiveIntent(
  id: 'intent-1',
  mode: IntentMode.needItem,
  platform: DeliveryPlatform.blinkit,
  itemName: 'Amul milk 500 ml',
  amountInr: 34,
  radiusM: RadiusM.m50,
  status: IntentStatus.active,
  renewCount: 0,
  expiresAt: DateTime.utc(2026, 12, 14, 10, 30),
  createdAt: DateTime.utc(2026, 12, 14, 10),
  landmark: 'Block C',
);

const _fallbackDraft = IntentDraft(
  mode: IntentMode.needItem,
  platform: DeliveryPlatform.blinkit,
  itemName: 'fallback',
  amountInr: 10,
  radiusM: RadiusM.m50,
  location: _freshPoint,
);

void main() {
  late _MockIntentRepository intentRepo;
  late _MockLocationService locationService;

  setUpAll(() {
    registerFallbackValue(_fallbackDraft);
  });

  setUp(() {
    intentRepo = _MockIntentRepository();
    locationService = _MockLocationService();
  });

  IntentSheetCubit buildCubit({
    Duration fixTimeout = IntentSheetCubit.defaultFixTimeout,
  }) => IntentSheetCubit.forTesting(
    intentRepo,
    locationService,
    fixTimeout: fixTimeout,
  );

  void fillValidForm(IntentSheetCubit cubit) {
    cubit
      ..setMode(IntentMode.needItem)
      ..setPlatform(DeliveryPlatform.blinkit)
      ..setItemName('Amul milk 500 ml')
      ..setAmountInr(34);
  }

  group('IntentSheetCubit validation', () {
    blocTest<IntentSheetCubit, IntentSheetState>(
      'rejects empty item name and missing amount without calling services',
      build: buildCubit,
      act: (cubit) => cubit.submit(),
      expect: () => [
        const IntentSheetState(
          status: IntentSheetStatus.invalid(
            itemNameInvalid: true,
            amountInvalid: true,
          ),
        ),
      ],
      verify: (_) {
        verifyZeroInteractions(locationService);
        verifyZeroInteractions(intentRepo);
      },
    );

    blocTest<IntentSheetCubit, IntentSheetState>(
      'rejects item name > 60 chars and out-of-range amounts',
      build: buildCubit,
      act: (cubit) async {
        cubit
          ..setItemName('a' * 61)
          ..setAmountInr(100001)
          ..setCartValueInr(-1)
          ..setFreeDeliveryThresholdInr(-5)
          ..setDeliveryFeeInr(-2);
        await cubit.submit();
      },
      expect: () => [
        isA<IntentSheetState>(),
        isA<IntentSheetState>(),
        isA<IntentSheetState>(),
        isA<IntentSheetState>(),
        isA<IntentSheetState>(),
        IntentSheetState(
          itemName: 'a' * 61,
          amountInr: 100001,
          cartValueInr: -1,
          freeDeliveryThresholdInr: -5,
          deliveryFeeInr: -2,
          status: const IntentSheetStatus.invalid(
            itemNameInvalid: true,
            amountInvalid: true,
            cartValueInvalid: true,
            thresholdInvalid: true,
            deliveryFeeInvalid: true,
          ),
        ),
      ],
      verify: (_) {
        verifyZeroInteractions(locationService);
        verifyZeroInteractions(intentRepo);
      },
    );

    blocTest<IntentSheetCubit, IntentSheetState>(
      'rejects amount 0',
      build: buildCubit,
      act: (cubit) async {
        cubit
          ..setItemName('Milk')
          ..setAmountInr(0);
        await cubit.submit();
      },
      expect: () => [
        isA<IntentSheetState>(),
        isA<IntentSheetState>(),
        const IntentSheetState(
          itemName: 'Milk',
          amountInr: 0,
          status: IntentSheetStatus.invalid(amountInvalid: true),
        ),
      ],
    );
  });

  group('IntentSheetCubit create & fresh-fix flow', () {
    blocTest<IntentSheetCubit, IntentSheetState>(
      'takes fresh fix and creates intent on LocationFixed',
      setUp: () {
        when(() => locationService.currentFix())
            .thenAnswer((_) async => const LocationFixed(_freshPoint));
        when(() => intentRepo.create(any()))
            .thenAnswer((_) async => Ok(_liveIntent));
      },
      build: buildCubit,
      act: (cubit) async {
        fillValidForm(cubit);
        await cubit.submit();
      },
      verify: (cubit) {
        expect(cubit.state.status, IntentSheetStatus.submitted(_liveIntent));
        final captured =
            verify(() => intentRepo.create(captureAny())).captured.single
                as IntentDraft;
        expect(captured.location, _freshPoint);
        expect(captured.itemName, 'Amul milk 500 ml');
        expect(captured.amountInr, 34);
      },
    );

    blocTest<IntentSheetCubit, IntentSheetState>(
      'offers saved location when fresh fix fails and savedLocation exists',
      setUp: () {
        when(() => locationService.currentFix())
            .thenAnswer((_) async => const LocationTimeout());
        when(() => intentRepo.create(any()))
            .thenAnswer((_) async => Ok(_liveIntent));
      },
      build: buildCubit,
      act: (cubit) async {
        cubit.initForCreate(savedLocation: _savedLocation);
        fillValidForm(cubit);
        await cubit.submit();
        expect(
          cubit.state.status,
          IntentSheetStatus.savedLocationFallback(_savedLocation),
        );
        await cubit.confirmSavedLocation();
      },
      verify: (cubit) {
        expect(cubit.state.status, IntentSheetStatus.submitted(_liveIntent));
        final captured =
            verify(() => intentRepo.create(captureAny())).captured.single
                as IntentDraft;
        expect(captured.location, _savedPoint);
        expect(captured.landmark, 'Main Gate');
      },
    );

    for (final entry in <(LocationFix, LocationFixFailureReason)>[
      (const LocationServiceOff(), LocationFixFailureReason.serviceOff),
      (const LocationDenied(), LocationFixFailureReason.denied),
      (const LocationDeniedForever(), LocationFixFailureReason.deniedForever),
      (const LocationTimeout(), LocationFixFailureReason.timeout),
    ]) {
      blocTest<IntentSheetCubit, IntentSheetState>(
        'emits locationFailed(${entry.$2.name}) when no saved location exists',
        setUp: () {
          when(() => locationService.currentFix())
              .thenAnswer((_) async => entry.$1);
        },
        build: buildCubit,
        act: (cubit) async {
          fillValidForm(cubit);
          await cubit.submit();
        },
        verify: (cubit) {
          expect(
            cubit.state.status,
            IntentSheetStatus.locationFailed(entry.$2),
          );
          verifyZeroInteractions(intentRepo);
        },
      );
    }

    test('times out fresh fix after 10 s and falls back to saved location', () {
      fakeAsync((async) {
        final completer = Completer<LocationFix>();
        when(() => locationService.currentFix())
            .thenAnswer((_) => completer.future);

        final cubit = buildCubit()
          ..initForCreate(savedLocation: _savedLocation);
        fillValidForm(cubit);
        unawaited(cubit.submit());
        async.flushMicrotasks();
        expect(cubit.state.status, const IntentSheetStatus.fixingLocation());

        async.elapse(const Duration(seconds: 10));
        expect(
          cubit.state.status,
          IntentSheetStatus.savedLocationFallback(_savedLocation),
        );
        unawaited(cubit.close());
      });
    });

    test('drops concurrent submit calls while in flight', () async {
      final fixCompleter = Completer<LocationFix>();
      when(() => locationService.currentFix())
          .thenAnswer((_) => fixCompleter.future);
      when(() => intentRepo.create(any()))
          .thenAnswer((_) async => Ok(_liveIntent));

      final cubit = buildCubit();
      addTearDown(cubit.close);
      fillValidForm(cubit);

      final first = cubit.submit();
      final second = cubit.submit();
      fixCompleter.complete(const LocationFixed(_freshPoint));
      await Future.wait([first, second]);

      verify(() => locationService.currentFix()).called(1);
      verify(() => intentRepo.create(any())).called(1);
    });
  });

  group('IntentSheetCubit edit flow', () {
    blocTest<IntentSheetCubit, IntentSheetState>(
      'updates without requesting fresh fix when moveLocation is false',
      setUp: () {
        when(
          () => intentRepo.update(
            'intent-1',
            any(),
            moveLocation: any(named: 'moveLocation'),
          ),
        ).thenAnswer((_) async => Ok(_liveIntent));
      },
      build: buildCubit,
      act: (cubit) async {
        cubit
          ..initForEdit(_liveIntent, savedLocation: _savedLocation)
          ..setItemName('Curd 400 g');
        await cubit.submit();
      },
      verify: (cubit) {
        expect(cubit.state.status, IntentSheetStatus.submitted(_liveIntent));
        verifyZeroInteractions(locationService);
        verify(() => intentRepo.update('intent-1', any())).called(1);
      },
    );

    blocTest<IntentSheetCubit, IntentSheetState>(
      'takes fresh fix and sends moveLocation: true when requested',
      setUp: () {
        when(() => locationService.currentFix())
            .thenAnswer((_) async => const LocationFixed(_freshPoint));
        when(
          () => intentRepo.update(
            'intent-1',
            any(),
            moveLocation: any(named: 'moveLocation'),
          ),
        ).thenAnswer((_) async => Ok(_liveIntent));
      },
      build: buildCubit,
      act: (cubit) async {
        cubit
          ..initForEdit(_liveIntent)
          ..setMoveLocation(true);
        await cubit.submit();
      },
      verify: (cubit) {
        expect(cubit.state.status, IntentSheetStatus.submitted(_liveIntent));
        verify(() => locationService.currentFix()).called(1);
        verify(() => intentRepo.update('intent-1', any(), moveLocation: true))
            .called(1);
      },
    );
  });

  group('IntentSheetCubit error mapping', () {
    Future<IntentSheetStatus> submitWithError(AppFailure failure) async {
      when(() => locationService.currentFix())
          .thenAnswer((_) async => const LocationFixed(_freshPoint));
      when(() => intentRepo.create(any()))
          .thenAnswer((_) async => Err(failure));

      final cubit = buildCubit();
      addTearDown(cubit.close);
      fillValidForm(cubit);
      await cubit.submit();
      return cubit.state.status;
    }

    test('maps 429 THROTTLED with retryAfterS', () async {
      final status = await submitWithError(
        const ApiFailure(
          statusCode: 429,
          code: 'THROTTLED',
          details: {'retryAfterS': 42},
        ),
      );
      expect(status, const IntentSheetStatus.throttled(42));
    });

    test('maps domain and onboarding error codes', () async {
      expect(
        await submitWithError(
          const ApiFailure(statusCode: 409, code: 'INTENT_ALREADY_ACTIVE'),
        ),
        const IntentSheetStatus.blocked(
          IntentSheetBlockedReason.intentAlreadyActive,
        ),
      );
      expect(
        await submitWithError(
          const ApiFailure(statusCode: 409, code: 'INTENT_NOT_ACTIVE'),
        ),
        const IntentSheetStatus.blocked(
          IntentSheetBlockedReason.intentNotActive,
        ),
      );
      expect(
        await submitWithError(
          const ApiFailure(statusCode: 409, code: 'ALREADY_IN_GROUP'),
        ),
        const IntentSheetStatus.blocked(
          IntentSheetBlockedReason.alreadyInGroup,
        ),
      );
      expect(
        await submitWithError(
          const ApiFailure(statusCode: 403, code: 'LEGAL_ACCEPTANCE_REQUIRED'),
        ),
        const IntentSheetStatus.blocked(
          IntentSheetBlockedReason.legalAcceptanceRequired,
        ),
      );
      expect(
        await submitWithError(
          const ApiFailure(statusCode: 403, code: 'ONBOARDING_INCOMPLETE'),
        ),
        const IntentSheetStatus.blocked(
          IntentSheetBlockedReason.onboardingIncomplete,
        ),
      );
    });

    test('maps NetworkFailure and ServerUnavailableFailure', () async {
      expect(
        await submitWithError(const NetworkFailure()),
        const IntentSheetStatus.offline(),
      );
      expect(
        await submitWithError(const ServerUnavailableFailure()),
        const IntentSheetStatus.serverWaking(),
      );
    });

    test('toString redacts coordinates', () {
      final cubit = buildCubit()..initForCreate(savedLocation: _savedLocation);
      addTearDown(cubit.close);
      expect(cubit.state.toString(), isNot(contains('28.63')));
      expect(cubit.state.toString(), isNot(contains('77.44')));
    });

    test('setters and generic ApiFailure work as expected', () async {
      when(() => locationService.currentFix())
          .thenAnswer((_) async => const LocationTimeout());
      when(() => intentRepo.create(any())).thenAnswer(
        (_) async =>
            const Err(ApiFailure(statusCode: 400, code: 'VALIDATION_FAILED')),
      );

      final cubit = IntentSheetCubit(intentRepo, locationService)
        ..setMode(IntentMode.ordering)
        ..setPlatform(DeliveryPlatform.zepto)
        ..setItemName('Eggs')
        ..setAmountInr(80)
        ..setLandmark('Gate 2')
        ..setRadiusM(RadiusM.m100)
        ..setSavedLocation(_savedLocation);
      addTearDown(cubit.close);

      await cubit.submit();
      expect(
        cubit.state.status,
        IntentSheetStatus.savedLocationFallback(_savedLocation),
      );

      await cubit.confirmSavedLocation();
      expect(
        cubit.state.status,
        const IntentSheetStatus.failure(
          ApiFailure(statusCode: 400, code: 'VALIDATION_FAILED'),
        ),
      );
    });
  });
}

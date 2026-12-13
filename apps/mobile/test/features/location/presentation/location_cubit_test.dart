import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae/features/location/domain/location_fix.dart';
import 'package:nearbae/features/location/domain/location_service.dart';
import 'package:nearbae/features/location/domain/saved_location.dart';
import 'package:nearbae/features/location/presentation/cubit/location_cubit.dart';

class _MockStorage extends Mock implements Storage;

class _MockLocationService extends Mock implements LocationService;

const _rawPoint = GeoPoint(lat: 18.520432, lng: 73.856789);
const _roundedPoint = GeoPoint(lat: 18.5204, lng: 73.8568);

void main() {
  late Storage storage;
  late _MockLocationService locationService;

  setUp(() {
    storage = _MockStorage();
    locationService = _MockLocationService();
    when(() => storage.read(any())).thenReturn(null);
    when(() => storage.write(any(), any<dynamic>())).thenAnswer((_) async {});
    when(() => storage.delete(any())).thenAnswer((_) async {});
    when(() => storage.clear()).thenAnswer((_) async {});
    HydratedBloc.storage = storage;
  });

  tearDown(() {
    HydratedBloc.storage = null;
  });

  LocationCubit buildCubit() => LocationCubit(locationService);

  group('LocationCubit', () {
    test(
      'defaults to idle with hasLocation, skipped, and canContinue false',
      () {
        final cubit = buildCubit();
        addTearDown(cubit.close);
        expect(cubit.hasLocation, isFalse);
        expect(cubit.skipped, isFalse);
        expect(cubit.canContinue, isFalse);
        expect(cubit.state.status, const LocationStatus.idle());
      },
    );

    test('state toString never exposes coordinates', () {
      final state = LocationState(
        pendingPoint: _roundedPoint,
        savedLocation: SavedLocation(
          point: _roundedPoint,
          savedAt: DateTime.utc(2026),
          landmark: 'Near Metro',
        ),
        status: const LocationStatus.fixed(_roundedPoint),
      );
      final text = state.toString();
      expect(text, isNot(contains('18.5204')));
      expect(text, isNot(contains('73.8568')));
    });

    blocTest<LocationCubit, LocationState>(
      'requestFix rounds coordinates and emits fixing then fixed',
      setUp: () {
        when(() => locationService.currentFix())
            .thenAnswer((_) async => const LocationFixed(_rawPoint));
      },
      build: buildCubit,
      act: (cubit) => cubit.requestFix(),
      expect: () => [
        const LocationState(status: LocationStatus.fixing()),
        const LocationState(
          pendingPoint: _roundedPoint,
          status: LocationStatus.fixed(_roundedPoint),
        ),
      ],
    );

    blocTest<LocationCubit, LocationState>(
      'requestFix maps serviceOff, denied, deniedForever, and timeout',
      setUp: () {
        final responses = [
          const LocationServiceOff(),
          const LocationDenied(),
          const LocationDeniedForever(),
          const LocationTimeout(),
        ];
        var index = 0;
        when(() => locationService.currentFix())
            .thenAnswer((_) async => responses[index++]);
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.requestFix();
        await cubit.requestFix();
        await cubit.requestFix();
        await cubit.requestFix();
      },
      expect: () => [
        const LocationState(status: LocationStatus.fixing()),
        const LocationState(status: LocationStatus.serviceOff()),
        const LocationState(status: LocationStatus.fixing()),
        const LocationState(status: LocationStatus.denied()),
        const LocationState(status: LocationStatus.fixing()),
        const LocationState(status: LocationStatus.deniedForever()),
        const LocationState(status: LocationStatus.fixing()),
        const LocationState(status: LocationStatus.timeout()),
      ],
    );

    blocTest<LocationCubit, LocationState>(
      'drops concurrent requestFix calls while in flight',
      setUp: () {
        final gate = Completer<LocationFix>();
        when(() => locationService.currentFix()).thenAnswer((_) => gate.future);
        scheduleMicrotask(() => gate.complete(const LocationFixed(_rawPoint)));
      },
      build: buildCubit,
      act: (cubit) async {
        final first = cubit.requestFix();
        await cubit.requestFix();
        await first;
      },
      expect: () => [
        const LocationState(status: LocationStatus.fixing()),
        const LocationState(
          pendingPoint: _roundedPoint,
          status: LocationStatus.fixed(_roundedPoint),
        ),
      ],
      verify: (_) => verify(() => locationService.currentFix()).called(1),
    );

    test(
      'landmarkChanged and save persist SavedLocation and set hasLocation',
      () {
        final cubit = buildCubit();
        addTearDown(cubit.close);

        // No point yet: save is a no-op.
        cubit
          ..landmarkChanged('  Near Metro  ')
          ..save();
        expect(cubit.hasLocation, isFalse);

        cubit
          ..emit(
            cubit.state.copyWith(
              pendingPoint: _roundedPoint,
              status: const LocationStatus.fixed(_roundedPoint),
            ),
          )
          ..save();

        expect(cubit.hasLocation, isTrue);
        expect(cubit.state.savedLocation!.point, _roundedPoint);
        expect(cubit.state.savedLocation!.landmark, 'Near Metro');
        expect(cubit.state.landmark, 'Near Metro');
        expect(cubit.state.pendingPoint, isNull);
        expect(cubit.state.status, isA<LocationStatusSaved>());
      },
    );

    test(
      'openSettings calls location settings when serviceOff else app settings',
      () async {
        when(() => locationService.openLocationSettings())
            .thenAnswer((_) async => true);
        when(() => locationService.openAppSettings())
            .thenAnswer((_) async => true);

        final cubit = buildCubit();
        addTearDown(cubit.close);

        expect(await cubit.openSettings(), isTrue);
        verify(() => locationService.openAppSettings()).called(1);

        cubit.emit(const LocationState(status: LocationStatus.serviceOff()));
        expect(await cubit.openSettings(), isTrue);
        verify(() => locationService.openLocationSettings()).called(1);
      },
    );

    test(
      'toJson and fromJson round-trip SavedLocation and handle bad data',
      () {
        final cubit = buildCubit();
        addTearDown(cubit.close);

        final saved = SavedLocation(
          point: _roundedPoint,
          landmark: 'Main Gate',
          savedAt: DateTime.utc(2026, 12, 14),
        );
        final json = cubit.toJson(
          LocationState(savedLocation: saved, landmark: 'Main Gate'),
        );
        final restored = cubit.fromJson(json!);

        expect(restored?.savedLocation, saved);
        expect(restored?.landmark, 'Main Gate');
        expect(restored?.skipped, isFalse);
        expect(restored?.status, LocationStatus.saved(saved));

        expect(cubit.fromJson(<String, dynamic>{}), const LocationState());
        expect(
          cubit.fromJson(<String, dynamic>{'savedLocation': 'bad'}),
          const LocationState(),
        );
        expect(
          cubit.fromJson(<String, dynamic>{
            'savedLocation': <String, dynamic>{'point': 'bad'},
          }),
          const LocationState(),
        );
      },
    );

    test('skip persists via toJson/fromJson and save clears skipped', () {
      final cubit = buildCubit();
      addTearDown(cubit.close);

      cubit.skip();
      expect(cubit.skipped, isTrue);
      expect(cubit.hasLocation, isFalse);
      expect(cubit.canContinue, isTrue);

      final json = cubit.toJson(cubit.state);
      expect(json?['skipped'], isTrue);
      final restored = cubit.fromJson(json!);
      expect(restored?.skipped, isTrue);
      expect(restored?.canContinue, isTrue);

      cubit
        ..emit(
          cubit.state.copyWith(
            pendingPoint: _roundedPoint,
            status: const LocationStatus.fixed(_roundedPoint),
          ),
        )
        ..save();

      expect(cubit.hasLocation, isTrue);
      expect(cubit.skipped, isFalse);
      expect(cubit.canContinue, isTrue);
      expect(cubit.toJson(cubit.state)?['skipped'], isFalse);

      expect(
        cubit.fromJson(<String, dynamic>{'skipped': 'not-a-bool'})?.skipped,
        isFalse,
      );
    });

    test('clear resets state and deletes hydrated storage', () async {
      final cubit = buildCubit();
      addTearDown(cubit.close);

      cubit
        ..landmarkChanged('Near Metro')
        ..emit(
          cubit.state.copyWith(
            pendingPoint: _roundedPoint,
            status: const LocationStatus.fixed(_roundedPoint),
          ),
        )
        ..save()
        ..skip();

      expect(cubit.hasLocation, isTrue);
      expect(cubit.skipped, isTrue);

      await cubit.clear();

      expect(cubit.state, const LocationState());
      expect(cubit.hasLocation, isFalse);
      expect(cubit.skipped, isFalse);
      expect(cubit.canContinue, isFalse);
      verify(() => storage.delete('LocationCubit')).called(1);
    });
  });
}

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/circles/domain/circle.dart';
import 'package:nearbae/features/circles/domain/circles_repository.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae/features/circles/presentation/cubit/request_circle_cubit.dart';
import 'package:nearbae/features/location/domain/location_fix.dart';
import 'package:nearbae/features/location/domain/location_service.dart';

class _MockCirclesRepository extends Mock implements CirclesRepository;

class _MockLocationService extends Mock implements LocationService;

const _point = GeoPoint(lat: 18.5204, lng: 73.8567);

const _createdCircle = MyCircle(
  circle: Circle(
    id: 'c9',
    name: 'Maple Residency',
    type: CircleType.society,
    city: 'Pune',
    womenOnly: true,
    memberCount: 1,
    isMember: true,
    landmark: 'Near Main Gate',
  ),
  role: CircleRole.admin,
  verifiedBy: CircleVerifiedBy.admin,
);

void main() {
  late _MockCirclesRepository repo;
  late _MockLocationService locationService;

  setUpAll(() {
    registerFallbackValue(
      const NewCircle(
        name: 'Fallback',
        type: CircleType.hostel,
        city: 'City',
        womenOnly: false,
        point: _point,
      ),
    );
  });

  setUp(() {
    repo = _MockCirclesRepository();
    locationService = _MockLocationService();
  });

  RequestCircleCubit buildCubit() => RequestCircleCubit(repo, locationService);

  group('RequestCircleState validation', () {
    test('validates name (2-60), city (2-40), landmark (<=80), location', () {
      const empty = RequestCircleState();
      expect(empty.nameError, CircleNameError.empty);
      expect(empty.cityError, CircleCityError.empty);
      expect(empty.landmarkError, isNull);
      expect(empty.locationMissing, isTrue);
      expect(empty.isValid, isFalse);

      final tooShort = RequestCircleState(
        name: ' A ',
        city: ' P ',
        landmark: 'x' * 81,
      );
      expect(tooShort.nameError, CircleNameError.tooShort);
      expect(tooShort.cityError, CircleCityError.tooShort);
      expect(tooShort.landmarkError, CircleLandmarkError.tooLong);

      final tooLong = RequestCircleState(name: 'n' * 61, city: 'c' * 41);
      expect(tooLong.nameError, CircleNameError.tooLong);
      expect(tooLong.cityError, CircleCityError.tooLong);

      const valid = RequestCircleState(
        name: 'Maple Residency',
        city: 'Pune',
        landmark: 'Near Main Gate',
        point: _point,
      );
      expect(valid.nameError, isNull);
      expect(valid.cityError, isNull);
      expect(valid.landmarkError, isNull);
      expect(valid.locationMissing, isFalse);
      expect(valid.isValid, isTrue);
    });

    test('toString never exposes coordinates', () {
      const state = RequestCircleState(point: _point);
      expect(state.toString(), isNot(contains('18.5204')));
      expect(state.toString(), isNot(contains('73.8567')));
    });
  });

  group('RequestCircleCubit', () {
    blocTest<RequestCircleCubit, RequestCircleState>(
      'updates form fields',
      build: buildCubit,
      act: (cubit) {
        cubit
          ..nameChanged('Maple Residency')
          ..typeChanged(CircleType.society)
          ..cityChanged('Pune')
          ..landmarkChanged('Near Main Gate')
          ..womenOnlyChanged(value: true);
      },
      verify: (cubit) {
        expect(cubit.state.name, 'Maple Residency');
        expect(cubit.state.type, CircleType.society);
        expect(cubit.state.city, 'Pune');
        expect(cubit.state.landmark, 'Near Main Gate');
        expect(cubit.state.womenOnly, isTrue);
      },
    );

    blocTest<RequestCircleCubit, RequestCircleState>(
      'useCurrentLocation stores point when fix succeeds',
      setUp: () {
        when(() => locationService.currentFix())
            .thenAnswer((_) async => const LocationFixed(_point));
      },
      build: buildCubit,
      act: (cubit) => cubit.useCurrentLocation(),
      expect: () => [
        const RequestCircleState(status: RequestCircleStatus.fixingLocation()),
        const RequestCircleState(point: _point),
      ],
    );

    blocTest<RequestCircleCubit, RequestCircleState>(
      'useCurrentLocation records locationIssue when fix fails',
      setUp: () {
        when(() => locationService.currentFix())
            .thenAnswer((_) async => const LocationDenied());
      },
      build: buildCubit,
      act: (cubit) => cubit.useCurrentLocation(),
      expect: () => [
        const RequestCircleState(status: RequestCircleStatus.fixingLocation()),
        const RequestCircleState(locationIssue: LocationDenied()),
      ],
    );

    blocTest<RequestCircleCubit, RequestCircleState>(
      'submit reveals errors and does not call repo when invalid',
      build: buildCubit,
      act: (cubit) => cubit.submit(),
      expect: () => [const RequestCircleState(showErrors: true)],
      verify: (_) => verifyZeroInteractions(repo),
    );

    blocTest<RequestCircleCubit, RequestCircleState>(
      'submit creates circle and emits created status',
      setUp: () {
        when(() => repo.create(any()))
            .thenAnswer((_) async => const Ok(_createdCircle));
      },
      build: buildCubit,
      seed: () => const RequestCircleState(
        name: '  Maple Residency  ',
        type: CircleType.society,
        city: '  Pune  ',
        landmark: '  Near Main Gate  ',
        womenOnly: true,
        point: _point,
      ),
      act: (cubit) => cubit.submit(),
      expect: () => [
        const RequestCircleState(
          name: '  Maple Residency  ',
          type: CircleType.society,
          city: '  Pune  ',
          landmark: '  Near Main Gate  ',
          womenOnly: true,
          point: _point,
          showErrors: true,
        ),
        const RequestCircleState(
          name: '  Maple Residency  ',
          type: CircleType.society,
          city: '  Pune  ',
          landmark: '  Near Main Gate  ',
          womenOnly: true,
          point: _point,
          showErrors: true,
          status: RequestCircleStatus.submitting(),
        ),
        const RequestCircleState(
          name: '  Maple Residency  ',
          type: CircleType.society,
          city: '  Pune  ',
          landmark: '  Near Main Gate  ',
          womenOnly: true,
          point: _point,
          showErrors: true,
          status: RequestCircleStatus.created(_createdCircle),
        ),
      ],
      verify: (_) {
        verify(
          () => repo.create(
            const NewCircle(
              name: 'Maple Residency',
              type: CircleType.society,
              city: 'Pune',
              womenOnly: true,
              point: _point,
              landmark: 'Near Main Gate',
            ),
          ),
        ).called(1);
      },
    );

    blocTest<RequestCircleCubit, RequestCircleState>(
      'submit emits throttled on THROTTLED error',
      setUp: () {
        when(() => repo.create(any())).thenAnswer(
          (_) async =>
              const Err(ApiFailure(statusCode: 429, code: 'THROTTLED')),
        );
      },
      build: buildCubit,
      seed: () => const RequestCircleState(
        name: 'Maple Residency',
        city: 'Pune',
        point: _point,
      ),
      act: (cubit) => cubit.submit(),
      expect: () => [
        const RequestCircleState(
          name: 'Maple Residency',
          city: 'Pune',
          point: _point,
          showErrors: true,
        ),
        const RequestCircleState(
          name: 'Maple Residency',
          city: 'Pune',
          point: _point,
          showErrors: true,
          status: RequestCircleStatus.submitting(),
        ),
        const RequestCircleState(
          name: 'Maple Residency',
          city: 'Pune',
          point: _point,
          showErrors: true,
          status: RequestCircleStatus.throttled(
            ApiFailure(statusCode: 429, code: 'THROTTLED'),
          ),
        ),
      ],
    );

    blocTest<RequestCircleCubit, RequestCircleState>(
      'submit emits failure on other errors and drops duplicate submits',
      setUp: () {
        final gate = Completer<Result<MyCircle, AppFailure>>();
        when(() => repo.create(any())).thenAnswer((_) => gate.future);
        scheduleMicrotask(() => gate.complete(const Err(NetworkFailure())));
      },
      build: buildCubit,
      seed: () => const RequestCircleState(
        name: 'Maple Residency',
        city: 'Pune',
        point: _point,
      ),
      act: (cubit) async {
        final first = cubit.submit();
        await cubit.submit();
        await first;
      },
      expect: () => [
        const RequestCircleState(
          name: 'Maple Residency',
          city: 'Pune',
          point: _point,
          showErrors: true,
        ),
        const RequestCircleState(
          name: 'Maple Residency',
          city: 'Pune',
          point: _point,
          showErrors: true,
          status: RequestCircleStatus.submitting(),
        ),
        const RequestCircleState(
          name: 'Maple Residency',
          city: 'Pune',
          point: _point,
          showErrors: true,
          status: RequestCircleStatus.failure(NetworkFailure()),
        ),
      ],
      verify: (_) => verify(() => repo.create(any())).called(1),
    );
  });
}

import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/circles/domain/circle.dart';
import 'package:nearbae/features/circles/domain/circles_repository.dart';
import 'package:nearbae/features/circles/presentation/cubit/join_circle_cubit.dart';
import 'package:nearbae/features/circles/presentation/cubit/women_only_cubit.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';
import 'package:nearbae/features/settings/domain/settings_repository.dart';

class _MockSettingsRepository extends Mock implements SettingsRepository;

class _MockCirclesRepository extends Mock implements CirclesRepository;

const _circle = Circle(
  id: 'w1',
  name: 'Rose Hostel',
  type: CircleType.hostel,
  city: 'Pune',
  womenOnly: true,
  memberCount: 15,
  isMember: false,
);

const _myCircle = MyCircle(
  circle: _circle,
  role: CircleRole.member,
  verifiedBy: CircleVerifiedBy.code,
);

void main() {
  late _MockSettingsRepository settingsRepo;
  late _MockCirclesRepository circlesRepo;

  setUp(() {
    settingsRepo = _MockSettingsRepository();
    circlesRepo = _MockCirclesRepository();
  });

  WomenOnlyCubit buildCubit({
    ProfileGender gender = ProfileGender.female,
    bool initialRadar = false,
  }) => WomenOnlyCubit(
    settingsRepo,
    circlesRepo,
    gender: gender,
    initialRadar: initialRadar,
  );

  group('WomenOnlyCubit', () {
    test('initializes radarEnabled from initialRadar', () {
      final cubit = buildCubit(initialRadar: true);
      addTearDown(cubit.close);

      expect(cubit.state.radarEnabled, isTrue);
    });

    test('enables radar toggle only when gender is female', () {
      final female = buildCubit();
      final male = buildCubit(gender: ProfileGender.male);
      final other = buildCubit(gender: ProfileGender.other);
      addTearDown(female.close);
      addTearDown(male.close);
      addTearDown(other.close);

      expect(female.state.canToggleRadar, isTrue);
      expect(male.state.canToggleRadar, isFalse);
      expect(other.state.canToggleRadar, isFalse);
    });

    blocTest<WomenOnlyCubit, WomenOnlyState>(
      'toggleRadar is ignored when user is not female',
      build: () => buildCubit(gender: ProfileGender.male),
      act: (cubit) => cubit.toggleRadar(enabled: true),
      expect: () => <WomenOnlyState>[],
      verify: (_) => verifyZeroInteractions(settingsRepo),
    );

    blocTest<WomenOnlyCubit, WomenOnlyState>(
      'toggleRadar updates radarEnabled on success',
      setUp: () {
        when(() => settingsRepo.setWomenOnlyRadar(true))
            .thenAnswer((_) async => const Ok(true));
      },
      build: buildCubit,
      act: (cubit) => cubit.toggleRadar(enabled: true),
      expect: () => [
        const WomenOnlyState(canToggleRadar: true, isToggling: true),
        const WomenOnlyState(canToggleRadar: true, radarEnabled: true),
      ],
    );

    blocTest<WomenOnlyCubit, WomenOnlyState>(
      'toggleRadar sets radarFailure on error and keeps previous value',
      setUp: () {
        when(() => settingsRepo.setWomenOnlyRadar(true)).thenAnswer(
          (_) async => const Err(
            ApiFailure(statusCode: 403, code: 'WOMEN_ONLY_NOT_ALLOWED'),
          ),
        );
      },
      build: buildCubit,
      act: (cubit) => cubit.toggleRadar(enabled: true),
      expect: () => [
        const WomenOnlyState(canToggleRadar: true, isToggling: true),
        const WomenOnlyState(
          canToggleRadar: true,
          radarFailure: ApiFailure(
            statusCode: 403,
            code: 'WOMEN_ONLY_NOT_ALLOWED',
          ),
        ),
      ],
    );

    blocTest<WomenOnlyCubit, WomenOnlyState>(
      'drops concurrent toggleRadar calls while in flight',
      setUp: () {
        final gate = Completer<Result<bool, AppFailure>>();
        when(() => settingsRepo.setWomenOnlyRadar(true))
            .thenAnswer((_) => gate.future);
        scheduleMicrotask(() => gate.complete(const Ok(true)));
      },
      build: buildCubit,
      act: (cubit) async {
        final first = cubit.toggleRadar(enabled: true);
        await cubit.toggleRadar(enabled: false);
        await first;
      },
      expect: () => [
        const WomenOnlyState(canToggleRadar: true, isToggling: true),
        const WomenOnlyState(canToggleRadar: true, radarEnabled: true),
      ],
      verify: (_) =>
          verify(() => settingsRepo.setWomenOnlyRadar(true)).called(1),
    );

    blocTest<WomenOnlyCubit, WomenOnlyState>(
      'forwards previewCode, joinCircle, and resetJoin through JoinCircleCubit',
      setUp: () {
        when(() => circlesRepo.preview('AB12CD34'))
            .thenAnswer((_) async => const Ok(_circle));
        when(() => circlesRepo.join('w1', 'AB12CD34'))
            .thenAnswer((_) async => const Ok(_myCircle));
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.previewCode('ab12cd34');
        await cubit.joinCircle('w1', 'ab12cd34');
        cubit.resetJoin();
      },
      expect: () => [
        const WomenOnlyState(
          canToggleRadar: true,
          joinState: JoinCircleState.loading(),
        ),
        const WomenOnlyState(
          canToggleRadar: true,
          joinState: JoinCircleState.previewed(
            circle: _circle,
            code: 'AB12CD34',
          ),
        ),
        const WomenOnlyState(
          canToggleRadar: true,
          joinState: JoinCircleState.loading(),
        ),
        const WomenOnlyState(
          canToggleRadar: true,
          joinState: JoinCircleState.joined(_myCircle),
        ),
        const WomenOnlyState(canToggleRadar: true),
      ],
    );
  });
}

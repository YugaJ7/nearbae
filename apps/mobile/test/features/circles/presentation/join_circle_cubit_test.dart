import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/circles/domain/circle.dart';
import 'package:nearbae/features/circles/domain/circles_repository.dart';
import 'package:nearbae/features/circles/presentation/cubit/join_circle_cubit.dart';

class _MockCirclesRepository extends Mock implements CirclesRepository;

const _circle = Circle(
  id: 'c1',
  name: 'Sunrise Hostel',
  type: CircleType.hostel,
  city: 'Pune',
  womenOnly: false,
  memberCount: 24,
  isMember: false,
);

const _myCircle = MyCircle(
  circle: _circle,
  role: CircleRole.member,
  verifiedBy: CircleVerifiedBy.code,
);

void main() {
  late _MockCirclesRepository repo;

  setUp(() {
    repo = _MockCirclesRepository();
  });

  JoinCircleCubit buildCubit() => JoinCircleCubit(repo);

  group('isValidInviteCode', () {
    test('accepts 8 Crockford Base32 chars after trim/uppercase', () {
      expect(isValidInviteCode('  ab12cd34  '), isTrue);
      expect(isValidInviteCode('01234567'), isTrue);
      expect(isValidInviteCode('ABCDEFGH'), isTrue);
    });

    test('rejects wrong length and excluded chars I, L, O, U', () {
      expect(isValidInviteCode('ABC123'), isFalse);
      expect(isValidInviteCode('ABCD12345'), isFalse);
      expect(isValidInviteCode('ABCD123I'), isFalse);
      expect(isValidInviteCode('ABCD123L'), isFalse);
      expect(isValidInviteCode('ABCD123O'), isFalse);
      expect(isValidInviteCode('ABCD123U'), isFalse);
      expect(isValidInviteCode('ABCD-234'), isFalse);
    });
  });

  group('JoinCircleCubit', () {
    test('initial state is idle', () {
      final cubit = buildCubit();
      addTearDown(cubit.close);
      expect(cubit.state, const JoinCircleState.idle());
    });

    blocTest<JoinCircleCubit, JoinCircleState>(
      'preview emits invalidCode without calling repository for bad code',
      build: buildCubit,
      act: (cubit) => cubit.preview('bad!'),
      expect: () => [const JoinCircleState.invalidCode()],
      verify: (_) => verifyZeroInteractions(repo),
    );

    blocTest<JoinCircleCubit, JoinCircleState>(
      'preview normalizes code and emits previewed on success',
      setUp: () {
        when(() => repo.preview('AB12CD34'))
            .thenAnswer((_) async => const Ok(_circle));
      },
      build: buildCubit,
      act: (cubit) => cubit.preview('  ab12cd34 '),
      expect: () => [
        const JoinCircleState.loading(),
        const JoinCircleState.previewed(circle: _circle, code: 'AB12CD34'),
      ],
    );

    blocTest<JoinCircleCubit, JoinCircleState>(
      'preview emits locked on INVITE_ATTEMPTS_LOCKED',
      setUp: () {
        when(() => repo.preview('AB12CD34')).thenAnswer(
          (_) async => const Err(
            ApiFailure(statusCode: 429, code: 'INVITE_ATTEMPTS_LOCKED'),
          ),
        );
      },
      build: buildCubit,
      act: (cubit) => cubit.preview('AB12CD34'),
      expect: () => [
        const JoinCircleState.loading(),
        const JoinCircleState.locked(
          ApiFailure(statusCode: 429, code: 'INVITE_ATTEMPTS_LOCKED'),
        ),
      ],
    );

    blocTest<JoinCircleCubit, JoinCircleState>(
      'preview emits failure on other errors',
      setUp: () {
        when(() => repo.preview('AB12CD34')).thenAnswer(
          (_) async => const Err(
            ApiFailure(statusCode: 404, code: 'CIRCLE_CODE_INVALID'),
          ),
        );
      },
      build: buildCubit,
      act: (cubit) => cubit.preview('AB12CD34'),
      expect: () => [
        const JoinCircleState.loading(),
        const JoinCircleState.failure(
          ApiFailure(statusCode: 404, code: 'CIRCLE_CODE_INVALID'),
        ),
      ],
    );

    blocTest<JoinCircleCubit, JoinCircleState>(
      'join emits invalidCode without calling repository for bad code',
      build: buildCubit,
      act: (cubit) => cubit.join('c1', 'short'),
      expect: () => [const JoinCircleState.invalidCode()],
      verify: (_) => verifyZeroInteractions(repo),
    );

    blocTest<JoinCircleCubit, JoinCircleState>(
      'join normalizes code and emits joined on success',
      setUp: () {
        when(() => repo.join('c1', 'AB12CD34'))
            .thenAnswer((_) async => const Ok(_myCircle));
      },
      build: buildCubit,
      act: (cubit) => cubit.join('c1', 'ab12cd34'),
      expect: () => [
        const JoinCircleState.loading(),
        const JoinCircleState.joined(_myCircle),
      ],
    );

    blocTest<JoinCircleCubit, JoinCircleState>(
      'join emits failure on CIRCLE_ALREADY_MEMBER',
      setUp: () {
        when(() => repo.join('c1', 'AB12CD34')).thenAnswer(
          (_) async => const Err(
            ApiFailure(statusCode: 409, code: 'CIRCLE_ALREADY_MEMBER'),
          ),
        );
      },
      build: buildCubit,
      act: (cubit) => cubit.join('c1', 'AB12CD34'),
      expect: () => [
        const JoinCircleState.loading(),
        const JoinCircleState.failure(
          ApiFailure(statusCode: 409, code: 'CIRCLE_ALREADY_MEMBER'),
        ),
      ],
    );

    blocTest<JoinCircleCubit, JoinCircleState>(
      'drops concurrent preview/join calls while in flight',
      setUp: () {
        final gate = Completer<Result<Circle, AppFailure>>();
        when(() => repo.preview('AB12CD34')).thenAnswer((_) => gate.future);
        scheduleMicrotask(() => gate.complete(const Ok(_circle)));
      },
      build: buildCubit,
      act: (cubit) async {
        final first = cubit.preview('AB12CD34');
        final second = cubit.preview('AB12CD34');
        final third = cubit.join('c1', 'AB12CD34');
        cubit.reset();
        await Future.wait([first, second, third]);
      },
      expect: () => [
        const JoinCircleState.loading(),
        const JoinCircleState.previewed(circle: _circle, code: 'AB12CD34'),
      ],
      verify: (_) {
        verify(() => repo.preview('AB12CD34')).called(1);
        verifyNever(() => repo.join(any(), any()));
      },
    );

    blocTest<JoinCircleCubit, JoinCircleState>(
      'reset returns to idle when no request is in flight',
      build: buildCubit,
      seed: () => const JoinCircleState.invalidCode(),
      act: (cubit) => cubit.reset(),
      expect: () => [const JoinCircleState.idle()],
    );
  });
}

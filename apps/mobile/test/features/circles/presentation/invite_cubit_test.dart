import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/circles/domain/circle.dart';
import 'package:nearbae/features/circles/domain/circles_repository.dart';
import 'package:nearbae/features/circles/presentation/cubit/invite_cubit.dart';

class _MockCirclesRepository extends Mock implements CirclesRepository;

const _link = InviteLink(
  code: 'AB12CD34',
  url: 'https://nearbae.app/invite/AB12CD34',
);

void main() {
  late _MockCirclesRepository repo;

  setUp(() {
    repo = _MockCirclesRepository();
  });

  InviteCubit buildCubit() => InviteCubit(repo);

  group('InviteCubit', () {
    test('initial state is idle and url is null', () {
      final cubit = buildCubit();
      addTearDown(cubit.close);
      expect(cubit.state, const InviteState.idle());
      expect(cubit.state.url, isNull);
    });

    blocTest<InviteCubit, InviteState>(
      'load emits loading then loaded exposing url',
      setUp: () {
        when(() => repo.inviteLink('c1'))
            .thenAnswer((_) async => const Ok(_link));
      },
      build: buildCubit,
      act: (cubit) => cubit.load('c1'),
      expect: () => [
        const InviteState.loading(),
        const InviteState.loaded(_link),
      ],
      verify: (cubit) {
        expect(cubit.state.url, 'https://nearbae.app/invite/AB12CD34');
      },
    );

    blocTest<InviteCubit, InviteState>(
      'load emits failure on error',
      setUp: () {
        when(() => repo.inviteLink('c1'))
            .thenAnswer((_) async => const Err(NetworkFailure()));
      },
      build: buildCubit,
      act: (cubit) => cubit.load('c1'),
      expect: () => [
        const InviteState.loading(),
        const InviteState.failure(NetworkFailure()),
      ],
    );

    blocTest<InviteCubit, InviteState>(
      'drops concurrent load calls while in flight',
      setUp: () {
        final gate = Completer<Result<InviteLink, AppFailure>>();
        when(() => repo.inviteLink('c1')).thenAnswer((_) => gate.future);
        scheduleMicrotask(() => gate.complete(const Ok(_link)));
      },
      build: buildCubit,
      act: (cubit) async {
        final first = cubit.load('c1');
        await cubit.load('c1');
        await first;
      },
      expect: () => [
        const InviteState.loading(),
        const InviteState.loaded(_link),
      ],
      verify: (_) => verify(() => repo.inviteLink('c1')).called(1),
    );
  });
}

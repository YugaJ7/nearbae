import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/intent/domain/intent.dart';
import 'package:nearbae/features/match/domain/match_group.dart';
import 'package:nearbae/features/match/domain/match_repository.dart';
import 'package:nearbae/features/match/presentation/cubit/match_cubit.dart';

class _MockMatchRepository extends Mock implements MatchRepository;

void main() {
  late _MockMatchRepository repo;

  setUp(() {
    repo = _MockMatchRepository();
  });

  const sampleGroup = MatchGroup(
    id: 'grp-1',
    platform: DeliveryPlatform.blinkit,
    members: [
      MatchMember(
        userId: 'u1',
        firstName: 'You',
        ratingUp: 3,
        ratingDown: 0,
        shareInr: 120,
        isActive: true,
      ),
      MatchMember(
        userId: 'u2',
        firstName: 'Riya',
        ratingUp: 12,
        ratingDown: 0,
        shareInr: 58,
        isActive: true,
      ),
    ],
  );

  blocTest<MatchCubit, MatchState>(
    'emits loading then loaded on success',
    build: () {
      when(() => repo.getGroup('grp-1'))
          .thenAnswer((_) async => const Ok(sampleGroup));
      return MatchCubit(repo);
    },
    act: (cubit) => cubit.load('grp-1'),
    expect: () => const [MatchState.loading(), MatchState.loaded(sampleGroup)],
  );

  blocTest<MatchCubit, MatchState>(
    'emits loading then failure on error',
    build: () {
      when(() => repo.getGroup('grp-1'))
          .thenAnswer((_) async => const Err(NetworkFailure()));
      return MatchCubit(repo);
    },
    act: (cubit) => cubit.load('grp-1'),
    expect: () => const [
      MatchState.loading(),
      MatchState.failure(NetworkFailure()),
    ],
  );

  blocTest<MatchCubit, MatchState>(
    'emits failure when the group has no members',
    build: () {
      when(() => repo.getGroup('grp-1')).thenAnswer(
        (_) async => const Ok(
          MatchGroup(
            id: 'grp-1',
            platform: DeliveryPlatform.blinkit,
            members: [],
          ),
        ),
      );
      return MatchCubit(repo);
    },
    act: (cubit) => cubit.load('grp-1'),
    expect: () => const [
      MatchState.loading(),
      MatchState.failure(UnknownFailure()),
    ],
  );
}

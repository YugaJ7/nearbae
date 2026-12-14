import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/circles/domain/circle.dart';
import 'package:nearbae/features/circles/domain/circles_repository.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';
import 'package:nearbae/features/circles/presentation/bloc/circle_search_bloc.dart';

class _MockCirclesRepository extends Mock implements CirclesRepository;

const _circle1 = Circle(
  id: 'c1',
  name: 'Sunrise Hostel',
  type: CircleType.hostel,
  city: 'Pune',
  womenOnly: false,
  memberCount: 24,
  isMember: true,
);

const _circle2 = Circle(
  id: 'c2',
  name: 'Oakwood PG',
  type: CircleType.pg,
  city: 'Pune',
  womenOnly: true,
  memberCount: 12,
  isMember: false,
);

const _myCircle1 = MyCircle(
  circle: _circle1,
  role: CircleRole.member,
  verifiedBy: CircleVerifiedBy.code,
);

const _point = GeoPoint(lat: 18.5204, lng: 73.8567);

void main() {
  late _MockCirclesRepository repo;

  setUp(() {
    repo = _MockCirclesRepository();
  });

  CircleSearchBloc buildBloc() => CircleSearchBloc(repo);

  group('CircleSearchBloc', () {
    test('initial state is idle', () {
      final bloc = buildBloc();
      addTearDown(bloc.close);
      expect(bloc.state, const CircleSearchState.idle());
    });

    blocTest<CircleSearchBloc, CircleSearchState>(
      'started loads mine and search results with near point',
      setUp: () {
        when(() => repo.mine()).thenAnswer((_) async => const Ok([_myCircle1]));
        when(() => repo.search(near: _point))
            .thenAnswer((_) async => const Ok([_circle1, _circle2]));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const CircleSearchEvent.started(near: _point)),
      expect: () => [
        const CircleSearchState.loading(),
        const CircleSearchState.results(
          items: [_circle1, _circle2],
          myCircleIds: {'c1'},
        ),
      ],
      verify: (_) {
        verify(() => repo.mine()).called(1);
        verify(() => repo.search(near: _point)).called(1);
      },
    );

    blocTest<CircleSearchBloc, CircleSearchState>(
      'started emits empty when search returns no items',
      setUp: () {
        when(() => repo.mine()).thenAnswer((_) async => const Ok([_myCircle1]));
        when(() => repo.search()).thenAnswer((_) async => const Ok(<Circle>[]));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const CircleSearchEvent.started()),
      expect: () => [
        const CircleSearchState.loading(),
        const CircleSearchState.empty(myCircleIds: {'c1'}),
      ],
    );

    blocTest<CircleSearchBloc, CircleSearchState>(
      'started emits failure when mine fails',
      setUp: () {
        when(() => repo.mine())
            .thenAnswer((_) async => const Err(NetworkFailure()));
        when(() => repo.search()).thenAnswer((_) async => const Ok([_circle1]));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const CircleSearchEvent.started()),
      expect: () => [
        const CircleSearchState.loading(),
        const CircleSearchState.failure(NetworkFailure()),
      ],
    );

    blocTest<CircleSearchBloc, CircleSearchState>(
      'started emits failure when search fails',
      setUp: () {
        when(() => repo.mine()).thenAnswer((_) async => const Ok([]));
        when(() => repo.search())
            .thenAnswer((_) async => const Err(ServerUnavailableFailure()));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const CircleSearchEvent.started()),
      expect: () => [
        const CircleSearchState.loading(),
        const CircleSearchState.failure(ServerUnavailableFailure()),
      ],
    );

    blocTest<CircleSearchBloc, CircleSearchState>(
      'queryChanged debounces rapid input and searches only the latest query',
      setUp: () {
        when(() => repo.search(query: 'oak'))
            .thenAnswer((_) async => const Ok([_circle2]));
      },
      build: buildBloc,
      act: (bloc) {
        bloc
          ..add(const CircleSearchEvent.queryChanged('o'))
          ..add(const CircleSearchEvent.queryChanged('oa'))
          ..add(const CircleSearchEvent.queryChanged('  oak  '));
      },
      wait: const Duration(milliseconds: 350),
      expect: () => [
        const CircleSearchState.loading(),
        const CircleSearchState.results(
          items: [_circle2],
          myCircleIds: <String>{},
        ),
      ],
      verify: (_) {
        verify(() => repo.search(query: 'oak')).called(1);
        verifyNoMoreInteractions(repo);
      },
    );

    blocTest<CircleSearchBloc, CircleSearchState>(
      'queryChanged with blank string passes null query and emits empty',
      setUp: () {
        when(() => repo.search()).thenAnswer((_) async => const Ok(<Circle>[]));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const CircleSearchEvent.queryChanged('   ')),
      wait: const Duration(milliseconds: 350),
      expect: () => [
        const CircleSearchState.loading(),
        const CircleSearchState.empty(myCircleIds: <String>{}),
      ],
    );

    blocTest<CircleSearchBloc, CircleSearchState>(
      'queryChanged is restartable and drops stale in-flight results',
      setUp: () {
        final slow = Completer<Result<List<Circle>, AppFailure>>();
        when(() => repo.search(query: 'slow')).thenAnswer((_) => slow.future);
        when(() => repo.search(query: 'fast'))
            .thenAnswer((_) async => const Ok([_circle2]));
      },
      build: buildBloc,
      act: (bloc) async {
        bloc.add(const CircleSearchEvent.queryChanged('slow'));
        await Future<void>.delayed(const Duration(milliseconds: 350));
        bloc.add(const CircleSearchEvent.queryChanged('fast'));
      },
      wait: const Duration(milliseconds: 400),
      expect: () => [
        const CircleSearchState.loading(),
        const CircleSearchState.results(
          items: [_circle2],
          myCircleIds: <String>{},
        ),
      ],
    );

    blocTest<CircleSearchBloc, CircleSearchState>(
      'slow started never overwrites a newer queryChanged result',
      setUp: () {
        final slowMine = Completer<Result<List<MyCircle>, AppFailure>>();
        final slowSearch = Completer<Result<List<Circle>, AppFailure>>();
        when(() => repo.mine()).thenAnswer((_) => slowMine.future);
        when(() => repo.search()).thenAnswer((_) => slowSearch.future);
        when(() => repo.search(query: 'oak'))
            .thenAnswer((_) async => const Ok([_circle2]));
        Future<void>.delayed(const Duration(milliseconds: 450), () {
          slowMine.complete(const Ok([_myCircle1]));
          slowSearch.complete(const Ok([_circle1]));
        });
      },
      build: buildBloc,
      act: (bloc) async {
        bloc.add(const CircleSearchEvent.started());
        await Future<void>.delayed(const Duration(milliseconds: 50));
        bloc.add(const CircleSearchEvent.queryChanged('oak'));
      },
      wait: const Duration(milliseconds: 550),
      expect: () => [
        const CircleSearchState.loading(),
        const CircleSearchState.results(
          items: [_circle2],
          myCircleIds: <String>{},
        ),
      ],
    );
  });
}

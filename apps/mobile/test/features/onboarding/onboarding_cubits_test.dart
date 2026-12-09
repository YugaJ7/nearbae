import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:nearbae/features/onboarding/presentation/cubit/onboarding_status_cubit.dart';

class _MockStorage extends Mock implements Storage;

void main() {
  late Storage storage;

  setUp(() {
    storage = _MockStorage();
    when(() => storage.read(any())).thenReturn(null);
    when(() => storage.write(any(), any<dynamic>())).thenAnswer((_) async {});
    when(() => storage.delete(any())).thenAnswer((_) async {});
    when(() => storage.clear()).thenAnswer((_) async {});
    HydratedBloc.storage = storage;
  });

  tearDown(() {
    HydratedBloc.storage = null;
  });

  group('OnboardingStatusCubit', () {
    test('defaults to false', () {
      final cubit = OnboardingStatusCubit();
      addTearDown(cubit.close);
      expect(cubit.state, isFalse);
    });

    blocTest<OnboardingStatusCubit, bool>(
      'markSeen emits true',
      build: OnboardingStatusCubit.new,
      act: (cubit) => cubit.markSeen(),
      expect: () => [true],
    );

    test('toJson and fromJson round-trip and handle bad data', () {
      final cubit = OnboardingStatusCubit();
      addTearDown(cubit.close);

      expect(cubit.toJson(true), <String, dynamic>{'seen': true});
      expect(cubit.fromJson(<String, dynamic>{'seen': true}), isTrue);
      expect(cubit.fromJson(<String, dynamic>{'seen': false}), isFalse);
      expect(cubit.fromJson(<String, dynamic>{'seen': 'invalid'}), isFalse);
      expect(cubit.fromJson(<String, dynamic>{}), isFalse);
    });
  });

  group('OnboardingCubit', () {
    test('starts at 0 and exposes isLast correctly', () {
      final cubit = OnboardingCubit();
      addTearDown(cubit.close);

      expect(cubit.state, 0);
      expect(cubit.isLast, isFalse);

      cubit.goTo(2);
      expect(cubit.isLast, isTrue);
    });

    blocTest<OnboardingCubit, int>(
      'next stops at page 2',
      build: OnboardingCubit.new,
      act: (cubit) {
        cubit
          ..next()
          ..next()
          ..next();
      },
      expect: () => [1, 2],
    );

    blocTest<OnboardingCubit, int>(
      'previous stops at page 0',
      build: OnboardingCubit.new,
      seed: () => 2,
      act: (cubit) {
        cubit
          ..previous()
          ..previous()
          ..previous();
      },
      expect: () => [1, 0],
    );

    blocTest<OnboardingCubit, int>(
      'goTo clamps out-of-range indices',
      build: OnboardingCubit.new,
      act: (cubit) {
        cubit
          ..goTo(10)
          ..goTo(-3)
          ..goTo(1);
      },
      expect: () => [2, 0, 1],
    );
  });
}

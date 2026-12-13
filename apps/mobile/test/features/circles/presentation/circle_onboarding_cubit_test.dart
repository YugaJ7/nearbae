import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/features/circles/presentation/cubit/circle_onboarding_cubit.dart';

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

  group('CircleOnboardingCubit', () {
    test('defaults to skipped false', () {
      final cubit = CircleOnboardingCubit();
      addTearDown(cubit.close);
      expect(cubit.skipped, isFalse);
      expect(cubit.state, const CircleOnboardingState());
    });

    blocTest<CircleOnboardingCubit, CircleOnboardingState>(
      'skip sets skipped true and reset sets skipped false',
      build: CircleOnboardingCubit.new,
      act: (cubit) {
        cubit
          ..skip()
          ..reset();
      },
      expect: () => [
        const CircleOnboardingState(skipped: true),
        const CircleOnboardingState(),
      ],
    );

    test('toJson and fromJson round-trip and handle bad data', () {
      final cubit = CircleOnboardingCubit();
      addTearDown(cubit.close);

      expect(
        cubit.toJson(const CircleOnboardingState(skipped: true)),
        <String, dynamic>{'skipped': true},
      );
      expect(
        cubit.fromJson(<String, dynamic>{'skipped': true}),
        const CircleOnboardingState(skipped: true),
      );
      expect(
        cubit.fromJson(<String, dynamic>{'skipped': false}),
        const CircleOnboardingState(),
      );
      expect(
        cubit.fromJson(<String, dynamic>{'skipped': 'nope'}),
        const CircleOnboardingState(),
      );
      expect(
        cubit.fromJson(<String, dynamic>{}),
        const CircleOnboardingState(),
      );
    });
  });
}

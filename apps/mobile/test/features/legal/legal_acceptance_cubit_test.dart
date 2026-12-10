import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/features/legal/presentation/cubit/legal_acceptance_cubit.dart';

void main() {
  group('LegalAcceptanceCubit', () {
    test('initial state has both false and canContinue is false', () {
      final cubit = LegalAcceptanceCubit();
      addTearDown(cubit.close);

      expect(cubit.state.ageConfirmed, isFalse);
      expect(cubit.state.termsAccepted, isFalse);
      expect(cubit.state.canContinue, isFalse);
    });

    blocTest<LegalAcceptanceCubit, LegalAcceptanceState>(
      'canContinue is true only when both checkboxes are true',
      build: LegalAcceptanceCubit.new,
      act: (cubit) {
        cubit
          ..setAgeConfirmed(true)
          ..setTermsAccepted(true);
      },
      expect: () => const [
        LegalAcceptanceState(ageConfirmed: true),
        LegalAcceptanceState(ageConfirmed: true, termsAccepted: true),
      ],
      verify: (cubit) => expect(cubit.state.canContinue, isTrue),
    );

    blocTest<LegalAcceptanceCubit, LegalAcceptanceState>(
      'toggling either checkbox off makes canContinue false',
      build: LegalAcceptanceCubit.new,
      seed: () => const LegalAcceptanceState(
        ageConfirmed: true,
        termsAccepted: true,
      ),
      act: (cubit) {
        cubit
          ..setAgeConfirmed(false)
          ..setAgeConfirmed(true)
          ..setTermsAccepted(false);
      },
      expect: () => const [
        LegalAcceptanceState(termsAccepted: true),
        LegalAcceptanceState(ageConfirmed: true, termsAccepted: true),
        LegalAcceptanceState(ageConfirmed: true),
      ],
      verify: (cubit) => expect(cubit.state.canContinue, isFalse),
    );
  });
}

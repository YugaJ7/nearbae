import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/features/auth/presentation/cubit/email_form_cubit.dart';

void main() {
  group('EmailFormCubit', () {
    test('has expected defaults and supports initialEmail', () {
      final cubit = EmailFormCubit();
      addTearDown(cubit.close);

      expect(cubit.state, const EmailFormState());
      expect(cubit.state.showError, isFalse);
      expect(cubit.state.hasError, isFalse);
      expect(cubit.state.isValid, isFalse);

      final prefilled = EmailFormCubit(initialEmail: 'Asha@Nearbae.in');
      addTearDown(prefilled.close);

      expect(prefilled.state.email, 'Asha@Nearbae.in');
      expect(prefilled.state.isValid, isTrue);
      expect(prefilled.state.showError, isFalse);
    });

    blocTest<EmailFormCubit, EmailFormState>(
      'keeps showError false while editing before first submit',
      build: EmailFormCubit.new,
      act: (cubit) => cubit.emailChanged('invalid'),
      expect: () => [
        const EmailFormState(email: 'invalid'),
      ],
      verify: (cubit) {
        expect(cubit.state.showError, isFalse);
        expect(cubit.state.hasError, isFalse);
      },
    );

    test('submit with invalid email sets showError true and returns null', () {
      final cubit = EmailFormCubit()..emailChanged('not-an-email');
      addTearDown(cubit.close);

      final result = cubit.submit();
      expect(result, isNull);
      expect(cubit.state.showError, isTrue);
      expect(cubit.state.hasError, isTrue);
    });

    test('submit with valid email returns trimmed lowercased email', () {
      final cubit = EmailFormCubit()..emailChanged('  Asha.Rao@Example.COM  ');
      addTearDown(cubit.close);

      final result = cubit.submit();
      expect(result, 'asha.rao@example.com');
      expect(cubit.state.showError, isTrue);
      expect(cubit.state.hasError, isFalse);
    });
  });
}

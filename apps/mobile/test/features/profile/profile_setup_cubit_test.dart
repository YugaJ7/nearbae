import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';
import 'package:nearbae/features/profile/presentation/cubit/profile_setup_cubit.dart';
import 'package:nearbae/features/profile/presentation/cubit/profile_setup_state.dart';

void main() {
  group('ProfileSetupCubit', () {
    test('has expected defaults', () {
      final cubit = ProfileSetupCubit();
      addTearDown(cubit.close);

      expect(cubit.state, const ProfileSetupState());
      expect(cubit.state.name, '');
      expect(cubit.state.gender, isNull);
      expect(cubit.state.avatarColor, AvatarColorId.blue);
      expect(cubit.state.upiId, '');
      expect(cubit.state.showErrors, isFalse);
      expect(cubit.state.isValid, isFalse);
    });

    blocTest<ProfileSetupCubit, ProfileSetupState>(
      'keeps showErrors false while editing fields before submit',
      build: ProfileSetupCubit.new,
      act: (cubit) {
        cubit
          ..nameChanged('  ')
          ..upiChanged('bad')
          ..avatarSelected(AvatarColorId.teal)
          ..genderSelected(ProfileGender.female);
      },
      expect: () => [
        const ProfileSetupState(name: '  '),
        const ProfileSetupState(name: '  ', upiId: 'bad'),
        const ProfileSetupState(
          name: '  ',
          upiId: 'bad',
          avatarColor: AvatarColorId.teal,
        ),
        const ProfileSetupState(
          name: '  ',
          upiId: 'bad',
          avatarColor: AvatarColorId.teal,
          gender: ProfileGender.female,
        ),
      ],
      verify: (cubit) {
        expect(cubit.state.showErrors, isFalse);
      },
    );

    test('submit when invalid sets showErrors true and returns null', () {
      final cubit = ProfileSetupCubit();
      addTearDown(cubit.close);

      final result = cubit.submit();
      expect(result, isNull);
      expect(cubit.state.showErrors, isTrue);
      expect(cubit.state.genderMissing, isTrue);
    });

    test(
      'submit when valid returns trimmed draft with null upiId when blank',
      () {
        final cubit = ProfileSetupCubit();
        addTearDown(cubit.close);

        cubit
          ..nameChanged('  Aditi Sharma  ')
          ..genderSelected(ProfileGender.female)
          ..avatarSelected(AvatarColorId.coral)
          ..upiChanged('   ');

        final draft = cubit.submit();
        expect(
          draft,
          const ProfileDraft(
            name: 'Aditi Sharma',
            gender: ProfileGender.female,
            avatarColor: AvatarColorId.coral,
          ),
        );
      },
    );

    test('submit when valid with upiId trims upiId', () {
      final cubit = ProfileSetupCubit();
      addTearDown(cubit.close);

      cubit
        ..nameChanged('Aman')
        ..genderSelected(ProfileGender.preferNot)
        ..upiChanged('  aman@upi  ');

      final draft = cubit.submit();
      expect(
        draft,
        const ProfileDraft(
          name: 'Aman',
          gender: ProfileGender.preferNot,
          avatarColor: AvatarColorId.blue,
          upiId: 'aman@upi',
        ),
      );
    });

    test('prefills state from initial draft', () {
      const initial = ProfileDraft(
        name: 'Riya',
        gender: ProfileGender.other,
        avatarColor: AvatarColorId.amber,
        upiId: 'riya@okaxis',
      );
      final cubit = ProfileSetupCubit(initial: initial);
      addTearDown(cubit.close);

      expect(
        cubit.state,
        const ProfileSetupState(
          name: 'Riya',
          gender: ProfileGender.other,
          avatarColor: AvatarColorId.amber,
          upiId: 'riya@okaxis',
        ),
      );
      expect(cubit.state.isValid, isTrue);
    });
  });
}

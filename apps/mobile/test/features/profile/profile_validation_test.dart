import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';
import 'package:nearbae/features/profile/domain/profile_validation.dart';

void main() {
  group('validateName', () {
    test('returns required for empty or whitespace-only names', () {
      expect(validateName(''), NameError.required);
      expect(validateName('   '), NameError.required);
      expect(validateName('\t\n'), NameError.required);
    });

    test('accepts up to 40 trimmed characters and rejects 41', () {
      final exact40 = 'a' * 40;
      final tooLong41 = 'a' * 41;

      expect(validateName(exact40), isNull);
      expect(validateName('  $exact40  '), isNull);
      expect(validateName(tooLong41), NameError.tooLong);
      expect(validateName('  $tooLong41  '), NameError.tooLong);
    });
  });

  group('validateUpiId', () {
    test('returns null when empty or whitespace-only (optional)', () {
      expect(validateUpiId(''), isNull);
      expect(validateUpiId('   '), isNull);
    });

    test('accepts valid UPI IDs and trims whitespace', () {
      expect(validateUpiId('aditi@okicici'), isNull);
      expect(validateUpiId('  aditi.k-1_2@upi  '), isNull);
    });

    test('returns invalid for malformed or over-long UPI IDs', () {
      expect(validateUpiId('aditi'), UpiError.invalid);
      expect(validateUpiId('a@1'), UpiError.invalid);
      expect(validateUpiId('a@okicici'), UpiError.invalid);

      final over60 = '${'a' * 55}@icici';
      expect(over60.length, 61);
      expect(validateUpiId(over60), UpiError.invalid);
    });
  });

  group('API enum values', () {
    test('ProfileGender apiValues match server constants', () {
      expect(ProfileGender.values.map((g) => g.apiValue).toList(), [
        'female',
        'male',
        'other',
        'prefer_not',
      ]);
    });

    test('AvatarColorId apiValues match server constants', () {
      expect(AvatarColorId.values.map((c) => c.apiValue).toList(), [
        'blue',
        'amber',
        'teal',
        'coral',
        'neutral',
      ]);
    });
  });
}

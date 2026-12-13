import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/features/auth/domain/email_address.dart';

void main() {
  group('isValidEmail', () {
    test('accepts standard and trimmed email addresses', () {
      expect(isValidEmail('user@example.com'), isTrue);
      expect(isValidEmail('  User.Name+tag@sub.example.co.in  '), isTrue);
    });

    test('rejects empty, whitespace-only, or internal-whitespace strings', () {
      expect(isValidEmail(''), isFalse);
      expect(isValidEmail('   '), isFalse);
      expect(isValidEmail('user name@example.com'), isFalse);
      expect(isValidEmail('user@exa mple.com'), isFalse);
    });

    test('rejects missing, empty local, or multiple @ symbols', () {
      expect(isValidEmail('userexample.com'), isFalse);
      expect(isValidEmail('@example.com'), isFalse);
      expect(isValidEmail('user@'), isFalse);
      expect(isValidEmail('a@b@example.com'), isFalse);
    });

    test('rejects domains without a valid dot label', () {
      expect(isValidEmail('user@localhost'), isFalse);
      expect(isValidEmail('user@.example.com'), isFalse);
      expect(isValidEmail('user@example.com.'), isFalse);
      expect(isValidEmail('user@example..com'), isFalse);
    });

    test('enforces maximum length of 254 characters after trimming', () {
      final local = 'a' * 242;
      final atLimit = '$local@example.com'; // 242 + 1 + 11 = 254
      expect(atLimit.length, 254);
      expect(isValidEmail('  $atLimit  '), isTrue);

      final overLimit = 'a$atLimit'; // 255
      expect(overLimit.length, 255);
      expect(isValidEmail(overLimit), isFalse);
    });
  });
}

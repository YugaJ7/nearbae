import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/features/home/domain/home_greeting.dart';

void main() {
  group('greetingPeriodFor', () {
    test('returns morning from 05:00 to 11:59', () {
      expect(
        greetingPeriodFor(DateTime(2026, 12, 17, 5)),
        GreetingPeriod.morning,
      );
      expect(
        greetingPeriodFor(DateTime(2026, 12, 17, 11, 59)),
        GreetingPeriod.morning,
      );
    });

    test('returns afternoon from 12:00 to 16:59', () {
      expect(
        greetingPeriodFor(DateTime(2026, 12, 17, 12)),
        GreetingPeriod.afternoon,
      );
      expect(
        greetingPeriodFor(DateTime(2026, 12, 17, 16, 59)),
        GreetingPeriod.afternoon,
      );
    });

    test('returns evening from 17:00 to 04:59', () {
      expect(
        greetingPeriodFor(DateTime(2026, 12, 17, 17)),
        GreetingPeriod.evening,
      );
      expect(
        greetingPeriodFor(DateTime(2026, 12, 17, 23, 30)),
        GreetingPeriod.evening,
      );
      expect(greetingPeriodFor(DateTime(2026, 12, 17)), GreetingPeriod.evening);
      expect(
        greetingPeriodFor(DateTime(2026, 12, 17, 4, 59)),
        GreetingPeriod.evening,
      );
    });
  });

  group('greetingFirstName', () {
    test('returns first word of trimmed display name', () {
      expect(greetingFirstName('  Aman Kumar  ', fallback: 'there'), 'Aman');
    });

    test('returns fallback when displayName is null or blank', () {
      expect(greetingFirstName(null, fallback: 'there'), 'there');
      expect(greetingFirstName('   ', fallback: 'there'), 'there');
    });
  });
}

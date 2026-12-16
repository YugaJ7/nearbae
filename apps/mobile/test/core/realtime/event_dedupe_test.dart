import 'package:flutter_test/flutter_test.dart';
import 'package:nearbae/core/realtime/event_dedupe.dart';

void main() {
  group('EventDedupe', () {
    test('accepts new eventId and drops repeated eventId', () {
      final now = DateTime.utc(2026, 12, 14, 10);
      final dedupe = EventDedupe.withOptions(clock: () => now);

      expect(dedupe.checkAndAdd('evt-1'), isTrue);
      expect(dedupe.checkAndAdd('evt-1'), isFalse);
      expect(dedupe.checkAndAdd('evt-2'), isTrue);
      expect(dedupe.length, 2);
    });

    test('enforces capacity 256 with LRU eviction', () {
      final now = DateTime.utc(2026, 12, 14, 10);
      final dedupe = EventDedupe.withOptions(clock: () => now);

      for (var i = 0; i < 256; i++) {
        expect(dedupe.checkAndAdd('evt-$i'), isTrue);
      }
      expect(dedupe.length, 256);

      // Touch evt-0 so evt-1 becomes the least recently used entry.
      expect(dedupe.checkAndAdd('evt-0'), isFalse);

      // Adding a 257th unique entry evicts evt-1, keeping evt-0.
      expect(dedupe.checkAndAdd('evt-256'), isTrue);
      expect(dedupe.length, 256);
      expect(dedupe.checkAndAdd('evt-0'), isFalse);
      expect(dedupe.checkAndAdd('evt-1'), isTrue);
    });

    test('expires entries after 10 minutes', () {
      var now = DateTime.utc(2026, 12, 14, 10);
      final dedupe = EventDedupe.withOptions(clock: () => now);

      expect(dedupe.checkAndAdd('evt-1'), isTrue);

      now = now.add(const Duration(minutes: 9, seconds: 59));
      expect(dedupe.checkAndAdd('evt-1'), isFalse);

      now = now.add(const Duration(seconds: 1));
      expect(dedupe.checkAndAdd('evt-1'), isTrue);
    });

    test('clear removes all entries', () {
      final dedupe = EventDedupe();
      expect(dedupe.checkAndAdd('evt-1'), isTrue);
      dedupe.clear();
      expect(dedupe.length, 0);
      expect(dedupe.checkAndAdd('evt-1'), isTrue);
    });
  });
}

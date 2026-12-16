import 'package:injectable/injectable.dart';

/// Clock function returning the current UTC time, injectable for tests.
typedef Clock = DateTime Function();

/// In-memory LRU cache with TTL for deduplicating realtime and FCM events by
/// `eventId` (docs/realtime-events.md §5.4).
///
/// Capacity defaults to 256 entries and each entry expires after 10 minutes.
@lazySingleton
class EventDedupe {
  /// Creates an [EventDedupe] cache with the default 256-entry capacity and
  /// 10-minute TTL.
  new() : capacity = defaultCapacity, ttl = defaultTtl, _clock = _defaultClock;

  /// Creates an [EventDedupe] cache with custom [capacity], [ttl], or [clock]
  /// for deterministic testing.
  new withOptions({
    this.capacity = defaultCapacity,
    this.ttl = defaultTtl,
    Clock? clock,
  }) : assert(capacity > 0, 'capacity must be positive'),
       _clock = clock ?? _defaultClock;

  /// Default maximum number of tracked event IDs.
  static const int defaultCapacity = 256;

  /// Default time-to-live for each tracked event ID.
  static const Duration defaultTtl = Duration(minutes: 10);

  /// Maximum number of entries retained in the LRU cache.
  final int capacity;

  /// Duration after which an entry is considered expired.
  final Duration ttl;

  final Clock _clock;

  // Dart's default Map literal is a LinkedHashMap preserving insertion order,
  // where the first key is the least-recently-used entry.
  final Map<String, DateTime> _expiresAt = <String, DateTime>{};

  static DateTime _defaultClock() => DateTime.now().toUtc();

  /// Number of entries currently stored (may include not-yet-pruned expired
  /// entries).
  int get length => _expiresAt.length;

  /// Checks whether [eventId] has already been seen within [ttl], and records
  /// it if it is new or expired.
  ///
  /// Returns `true` if [eventId] is new (or expired) and should be processed.
  /// Returns `false` if [eventId] is a live duplicate and should be dropped.
  bool checkAndAdd(String eventId) {
    final now = _clock();
    final existingExpiry = _expiresAt.remove(eventId);
    if (existingExpiry != null && now.isBefore(existingExpiry)) {
      // Refresh LRU position without extending the original TTL.
      _expiresAt[eventId] = existingExpiry;
      return false;
    }

    _pruneExpired(now);
    while (_expiresAt.length >= capacity) {
      _expiresAt.remove(_expiresAt.keys.first);
    }

    _expiresAt[eventId] = now.add(ttl);
    return true;
  }

  /// Removes all tracked event IDs.
  void clear() => _expiresAt.clear();

  void _pruneExpired(DateTime now) {
    _expiresAt.removeWhere((_, expiresAt) => !now.isBefore(expiresAt));
  }
}

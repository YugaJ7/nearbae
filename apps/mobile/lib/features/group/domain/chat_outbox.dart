import 'dart:convert';
import 'dart:math';

import 'package:meta/meta.dart';

/// Maximum number of unsent messages retained per group in the outbox.
const int maxOutboxEntriesPerGroup = 50;

/// Generates a 24-character URL-safe random client message ID using
/// [Random.secure].
String generateClientMessageId([Random? random]) {
  final rng = random ?? Random.secure();
  // 18 bytes encode to exactly 24 base64url characters with no '=' padding.
  final bytes = List<int>.generate(18, (_) => rng.nextInt(256));
  return base64UrlEncode(bytes);
}

/// An unsent chat message queued in the local outbox.
@immutable
final class OutboxEntry {
  /// Creates an [OutboxEntry].
  const new({
    required this.clientMessageId,
    required this.body,
    required this.createdAt,
    this.attempts = 0,
  });

  /// Deserializes an [OutboxEntry] from a JSON map.
  factory fromJson(Map<String, Object?> json) => OutboxEntry(
    clientMessageId: json['clientMessageId']! as String,
    body: json['body']! as String,
    createdAt: DateTime.parse(json['createdAt']! as String),
    attempts: (json['attempts'] as num?)?.toInt() ?? 0,
  );

  /// Like [OutboxEntry.fromJson], but returns `null` for a malformed map so a
  /// corrupted stored entry cannot break the whole outbox.
  static OutboxEntry? tryFromJson(Map<String, Object?> json) {
    final clientMessageId = json['clientMessageId'];
    final body = json['body'];
    final createdAt = json['createdAt'];
    final attempts = json['attempts'];
    if (clientMessageId is! String || body is! String || createdAt is! String) {
      return null;
    }
    final parsedAt = DateTime.tryParse(createdAt);
    if (parsedAt == null) return null;
    return OutboxEntry(
      clientMessageId: clientMessageId,
      body: body,
      createdAt: parsedAt,
      attempts: attempts is num ? attempts.toInt() : 0,
    );
  }

  /// Client-generated idempotency key (24 URL-safe characters).
  final String clientMessageId;

  /// Trimmed message text (1–1000 characters).
  final String body;

  /// Local creation timestamp.
  final DateTime createdAt;

  /// Number of delivery attempts made so far.
  final int attempts;

  /// Returns a copy of this entry with updated fields.
  OutboxEntry copyWith({
    String? clientMessageId,
    String? body,
    DateTime? createdAt,
    int? attempts,
  }) => OutboxEntry(
    clientMessageId: clientMessageId ?? this.clientMessageId,
    body: body ?? this.body,
    createdAt: createdAt ?? this.createdAt,
    attempts: attempts ?? this.attempts,
  );

  /// Serializes this entry to a JSON-compatible map.
  Map<String, Object?> toJson() => <String, Object?>{
    'clientMessageId': clientMessageId,
    'body': body,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'attempts': attempts,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OutboxEntry &&
          other.clientMessageId == clientMessageId &&
          other.body == body &&
          other.createdAt.isAtSameMomentAs(createdAt) &&
          other.attempts == attempts;

  @override
  int get hashCode =>
      Object.hash(clientMessageId, body, createdAt.toUtc(), attempts);
}

/// Persistent queue of unsent chat messages, keyed by group ID.
abstract interface class OutboxStore {
  /// Returns all queued entries for [groupId] in FIFO (oldest-first) order.
  Future<List<OutboxEntry>> list(String groupId);

  /// Appends [entry] to [groupId]'s queue, capping at
  /// [maxOutboxEntriesPerGroup] by dropping the oldest entries if full.
  Future<void> enqueue(String groupId, OutboxEntry entry);

  /// Increments the attempt counter for [clientMessageId] in [groupId].
  Future<void> incrementAttempts(String groupId, String clientMessageId);

  /// Removes [clientMessageId] from [groupId]'s queue.
  Future<void> remove(String groupId, String clientMessageId);

  /// Clears all queued entries for [groupId] (e.g. when the group ends).
  Future<void> clearGroup(String groupId);
}

/// In-memory [OutboxStore] implementation for unit tests.
@visibleForTesting
final class InMemoryOutboxStore implements OutboxStore {
  final Map<String, List<OutboxEntry>> _queues = {};

  @override
  Future<List<OutboxEntry>> list(String groupId) async =>
      List<OutboxEntry>.unmodifiable(_queues[groupId] ?? const []);

  @override
  Future<void> enqueue(String groupId, OutboxEntry entry) async {
    final queue = _queues.putIfAbsent(groupId, () => <OutboxEntry>[]);
    final existingIndex = queue.indexWhere(
      (e) => e.clientMessageId == entry.clientMessageId,
    );
    if (existingIndex >= 0) {
      queue[existingIndex] = entry;
    } else {
      queue.add(entry);
    }
    if (queue.length > maxOutboxEntriesPerGroup) {
      queue.removeRange(0, queue.length - maxOutboxEntriesPerGroup);
    }
  }

  @override
  Future<void> incrementAttempts(String groupId, String clientMessageId) async {
    final queue = _queues[groupId];
    if (queue == null) return;
    final index = queue.indexWhere((e) => e.clientMessageId == clientMessageId);
    if (index < 0) return;
    queue[index] = queue[index].copyWith(attempts: queue[index].attempts + 1);
  }

  @override
  Future<void> remove(String groupId, String clientMessageId) async {
    final queue = _queues[groupId];
    if (queue == null) return;
    queue.removeWhere((e) => e.clientMessageId == clientMessageId);
    if (queue.isEmpty) {
      _queues.remove(groupId);
    }
  }

  @override
  Future<void> clearGroup(String groupId) async {
    _queues.remove(groupId);
  }
}

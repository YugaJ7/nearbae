import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:meta/meta.dart';
import 'package:nearbae/features/group/domain/chat_outbox.dart';

/// [OutboxStore] persisted in [HydratedBloc.storage], so unsent messages
/// survive app restarts.
///
/// Every operation is a read-modify-write of one storage key and
/// [Storage.write] completes asynchronously, so operations run one at a time
/// in call order: concurrent callers never overwrite each other's changes.
@LazySingleton(as: OutboxStore)
final class HydratedOutboxStore implements OutboxStore {
  /// Creates a [HydratedOutboxStore] using the global [HydratedBloc.storage].
  new() : _storageProvider = _defaultStorage;

  /// Creates a [HydratedOutboxStore] backed by a custom [storage] for tests.
  @visibleForTesting
  new forTesting(Storage storage) : _storageProvider = (() => storage);

  static const String _keyPrefix = 'chat_outbox_';

  final Storage Function() _storageProvider;

  /// Completes when the most recently started operation has finished.
  Future<void> _tail = Future<void>.value();

  static Storage _defaultStorage() => HydratedBloc.storage;

  @override
  Future<List<OutboxEntry>> list(String groupId) =>
      _serialized(() async => _read(groupId));

  @override
  Future<void> enqueue(String groupId, OutboxEntry entry) => _serialized(() {
    final current = List<OutboxEntry>.of(_read(groupId));
    final existingIndex = current.indexWhere(
      (e) => e.clientMessageId == entry.clientMessageId,
    );
    if (existingIndex >= 0) {
      current[existingIndex] = entry;
    } else {
      current.add(entry);
    }
    if (current.length > maxOutboxEntriesPerGroup) {
      current.removeRange(0, current.length - maxOutboxEntriesPerGroup);
    }
    return _write(groupId, current);
  });

  @override
  Future<void> incrementAttempts(String groupId, String clientMessageId) =>
      _serialized(() async {
        final current = List<OutboxEntry>.of(_read(groupId));
        final index = current.indexWhere(
          (e) => e.clientMessageId == clientMessageId,
        );
        if (index < 0) return;
        current[index] = current[index].copyWith(
          attempts: current[index].attempts + 1,
        );
        await _write(groupId, current);
      });

  @override
  Future<void> remove(String groupId, String clientMessageId) =>
      _serialized(() async {
        final current = List<OutboxEntry>.of(_read(groupId));
        final beforeLength = current.length;
        current.removeWhere((e) => e.clientMessageId == clientMessageId);
        if (current.length == beforeLength) return;
        if (current.isEmpty) {
          await _delete(groupId);
        } else {
          await _write(groupId, current);
        }
      });

  @override
  Future<void> clearGroup(String groupId) =>
      _serialized(() => _delete(groupId));

  /// Runs [operation] after every previously started operation finished.
  Future<T> _serialized<T>(Future<T> Function() operation) {
    final result = _tail.then((_) => operation());
    // The chain only orders operations; each caller still gets its own error.
    _tail = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  String _key(String groupId) => '$_keyPrefix$groupId';

  List<OutboxEntry> _read(String groupId) {
    final raw = _storageProvider().read(_key(groupId));
    if (raw is! List<Object?>) return const [];
    return [
      for (final item in raw)
        if (item is Map<Object?, Object?>)
          ?OutboxEntry.tryFromJson(Map<String, Object?>.from(item)),
    ];
  }

  Future<void> _write(String groupId, List<OutboxEntry> entries) =>
      _storageProvider().write(_key(groupId), [
        for (final entry in entries) entry.toJson(),
      ]);

  Future<void> _delete(String groupId) =>
      _storageProvider().delete(_key(groupId));
}

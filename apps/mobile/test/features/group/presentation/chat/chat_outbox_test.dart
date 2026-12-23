import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/features/group/data/hydrated_outbox_store.dart';
import 'package:nearbae/features/group/domain/chat_outbox.dart';

class _MockStorage extends Mock implements Storage;

void main() {
  group('generateClientMessageId', () {
    test('generates 24 URL-safe characters', () {
      final urlSafe = RegExp(r'^[A-Za-z0-9_-]{24}$');
      final ids = <String>{};
      for (var i = 0; i < 20; i++) {
        final id = generateClientMessageId();
        expect(id, matches(urlSafe));
        ids.add(id);
      }
      expect(ids, hasLength(20));
    });

    test('uses provided Random instance', () {
      final a = generateClientMessageId(Random(42));
      final b = generateClientMessageId(Random(42));
      expect(a, equals(b));
      expect(a.length, 24);
    });
  });

  group('OutboxEntry', () {
    test('serializes and deserializes via JSON', () {
      final createdAt = DateTime.utc(2026, 12, 18, 10, 30);
      final entry = OutboxEntry(
        clientMessageId: 'abc123456789012345678901',
        body: 'On my way',
        createdAt: createdAt,
        attempts: 2,
      );

      final roundTripped = OutboxEntry.fromJson(entry.toJson());
      expect(roundTripped, equals(entry));
      expect(roundTripped.hashCode, equals(entry.hashCode));
    });

    test('tryFromJson skips malformed maps', () {
      final valid = OutboxEntry(
        clientMessageId: 'id-1',
        body: 'Hello',
        createdAt: DateTime.utc(2026, 12, 18, 10, 30),
      );
      expect(OutboxEntry.tryFromJson(valid.toJson()), valid);
      expect(OutboxEntry.tryFromJson({'body': 'no id'}), isNull);
      expect(
        OutboxEntry.tryFromJson({
          'clientMessageId': 'id-2',
          'body': 'Hi',
          'createdAt': 'not a date',
        }),
        isNull,
      );
    });

    test('copyWith updates only specified fields', () {
      final createdAt = DateTime.utc(2026, 12, 18, 10, 30);
      final entry = OutboxEntry(
        clientMessageId: 'id-1',
        body: 'Hello',
        createdAt: createdAt,
      );

      final updated = entry.copyWith(attempts: 3, body: 'Hello!');
      expect(updated.clientMessageId, 'id-1');
      expect(updated.body, 'Hello!');
      expect(updated.createdAt, createdAt);
      expect(updated.attempts, 3);
    });
  });

  group('InMemoryOutboxStore', () {
    late InMemoryOutboxStore store;

    setUp(() {
      store = InMemoryOutboxStore();
    });

    test(
      'enqueues in FIFO order, increments attempts, removes, and clears',
      () async {
        final t1 = DateTime.utc(2026, 12, 18, 10);
        final t2 = DateTime.utc(2026, 12, 18, 10, 1);
        final e1 = OutboxEntry(
          clientMessageId: 'c1',
          body: 'first',
          createdAt: t1,
        );
        final e2 = OutboxEntry(
          clientMessageId: 'c2',
          body: 'second',
          createdAt: t2,
        );

        expect(await store.list('g1'), isEmpty);

        await store.enqueue('g1', e1);
        await store.enqueue('g1', e2);
        await store.enqueue('g2', e1);

        expect(await store.list('g1'), [e1, e2]);

        await store.incrementAttempts('g1', 'c1');
        await store.incrementAttempts('g1', 'missing');
        await store.incrementAttempts('missing-group', 'c1');
        final afterIncrement = await store.list('g1');
        expect(afterIncrement.first.attempts, 1);

        await store.enqueue('g1', e2.copyWith(body: 'second-updated'));
        expect((await store.list('g1'))[1].body, 'second-updated');

        await store.remove('g1', 'c1');
        expect((await store.list('g1')).map((e) => e.clientMessageId), ['c2']);

        await store.clearGroup('g1');
        expect(await store.list('g1'), isEmpty);
        expect(await store.list('g2'), [e1]);

        await store.remove('g2', 'c1');
        expect(await store.list('g2'), isEmpty);
        await store.remove('g2', 'c1');
      },
    );

    test('caps queued entries per group at 50', () async {
      final base = DateTime.utc(2026, 12, 18, 10);
      for (var i = 0; i < 55; i++) {
        await store.enqueue(
          'g1',
          OutboxEntry(
            clientMessageId: 'id-$i',
            body: 'msg $i',
            createdAt: base.add(Duration(seconds: i)),
          ),
        );
      }

      final items = await store.list('g1');
      expect(items, hasLength(maxOutboxEntriesPerGroup));
      expect(items.first.clientMessageId, 'id-5');
      expect(items.last.clientMessageId, 'id-54');
    });
  });

  group('HydratedOutboxStore', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('nearbae_outbox_test_');
    });

    tearDown(() async {
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test(
      'persists entries across storage rebuilds and supports cap 50',
      () async {
        final storage1 = await HydratedStorage.build(
          storageDirectory: HydratedStorageDirectory(tempDir.path),
        );
        final store1 = HydratedOutboxStore.forTesting(storage1);
        final base = DateTime.utc(2026, 12, 18, 12);

        for (var i = 0; i < 52; i++) {
          await store1.enqueue(
            'group-a',
            OutboxEntry(
              clientMessageId: 'c-$i',
              body: 'Message $i',
              createdAt: base.add(Duration(seconds: i)),
            ),
          );
        }
        await store1.enqueue(
          'group-b',
          OutboxEntry(clientMessageId: 'b-1', body: 'Other', createdAt: base),
        );
        await store1.incrementAttempts('group-a', 'c-51');
        await storage1.close();

        // Rebuild storage from the same directory to verify disk persistence.
        final storage2 = await HydratedStorage.build(
          storageDirectory: HydratedStorageDirectory(tempDir.path),
        );
        final store2 = HydratedOutboxStore.forTesting(storage2);

        final groupA = await store2.list('group-a');
        expect(groupA, hasLength(maxOutboxEntriesPerGroup));
        expect(groupA.first.clientMessageId, 'c-2');
        expect(groupA.last.clientMessageId, 'c-51');
        expect(groupA.last.attempts, 1);

        expect((await store2.list('group-b')).single.body, 'Other');

        await store2.remove('group-b', 'b-1');
        expect(await store2.list('group-b'), isEmpty);

        await store2.clearGroup('group-a');
        expect(await store2.list('group-a'), isEmpty);
        await storage2.close();
      },
    );

    test(
      'serializes concurrent read-modify-writes so no entry is lost',
      () async {
        final storage = await HydratedStorage.build(
          storageDirectory: HydratedStorageDirectory(tempDir.path),
        );
        final store = HydratedOutboxStore.forTesting(storage);
        final base = DateTime.utc(2026, 12, 18, 12);

        // Not awaited one by one: each call reads before the previous write
        // would have landed without serialization.
        await Future.wait([
          for (var i = 0; i < 5; i++)
            store.enqueue(
              'g1',
              OutboxEntry(
                clientMessageId: 'c-$i',
                body: 'Message $i',
                createdAt: base.add(Duration(seconds: i)),
              ),
            ),
          store.incrementAttempts('g1', 'c-0'),
          store.remove('g1', 'c-1'),
        ]);

        final entries = await store.list('g1');
        expect(entries.map((e) => e.clientMessageId), [
          'c-0',
          'c-2',
          'c-3',
          'c-4',
        ]);
        expect(entries.first.attempts, 1);
        await storage.close();
      },
    );

    test('skips corrupted stored entries', () async {
      final mockStorage = _MockStorage();
      when(() => mockStorage.read('chat_outbox_g1')).thenReturn([
        {'clientMessageId': 'ok', 'body': 'Fine', 'createdAt': '2026-12-18'},
        {'body': 'missing id'},
        'not a map',
      ]);

      final store = HydratedOutboxStore.forTesting(mockStorage);
      expect((await store.list('g1')).map((e) => e.clientMessageId), ['ok']);
    });

    test('handles non-list storage payloads and missing removals', () async {
      final mockStorage = _MockStorage();
      when(() => mockStorage.read('chat_outbox_g1')).thenReturn('corrupt');
      when(() => mockStorage.write(any(), any<Object?>()))
          .thenAnswer((_) async {});
      when(() => mockStorage.delete(any())).thenAnswer((_) async {});

      final store = HydratedOutboxStore.forTesting(mockStorage);
      expect(await store.list('g1'), isEmpty);

      await store.incrementAttempts('g1', 'missing');
      await store.remove('g1', 'missing');
      verifyNever(() => mockStorage.write(any(), any<Object?>()));
    });
  });
}

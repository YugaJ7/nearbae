import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/group/domain/chat_message.dart';
import 'package:nearbae/features/group/domain/chat_outbox.dart';
import 'package:nearbae/features/group/domain/chat_repository.dart';
import 'package:nearbae/features/group/presentation/chat/chat_bloc.dart';
import 'package:nearbae/features/group/presentation/chat/chat_retry_policy.dart';

class _MockChatRepository extends Mock implements ChatRepository;

const _groupId = '6760000000000000000000f2';
const _myUserId = '675e00000000000000000019';
const _otherUserId = '675e00000000000000000088';

ChatMessage _serverMessage({
  required String id,
  required String body,
  required DateTime createdAt,
  String? clientMessageId,
  String? senderId = _otherUserId,
}) => ChatMessage(
  id: id,
  type: ChatMessageType.text,
  body: body,
  createdAt: createdAt,
  clientMessageId: clientMessageId,
  senderId: senderId,
);

void main() {
  late _MockChatRepository repo;
  late InMemoryOutboxStore outbox;
  late StreamController<ChatMessage> incomingController;
  late StreamController<void> reconnectedController;
  late int idCounter;
  late DateTime currentTime;

  ChatBloc buildBloc({
    ChatRetryPolicy retryPolicy = const ChatRetryPolicy(),
    bool withStreams = true,
  }) => ChatBloc(
    chatRepository: repo,
    outboxStore: outbox,
    groupId: _groupId,
    myUserId: _myUserId,
    incoming: withStreams
        ? incomingController.stream
        : const Stream<ChatMessage>.empty(),
    reconnected: withStreams
        ? reconnectedController.stream
        : const Stream<void>.empty(),
    idGenerator: () => 'client-id-${++idCounter}',
    clock: () => currentTime,
    retryPolicy: retryPolicy,
  );

  /// Answers every send with [answer] and records the client ids in order.
  List<String> stubSends(
    FutureOr<Result<ChatMessage, AppFailure>> Function(
      String clientMessageId,
      String body,
      int call,
    )
    answer,
  ) {
    final sent = <String>[];
    when(
      () => repo.sendMessage(
        _groupId,
        clientMessageId: any(named: 'clientMessageId'),
        body: any(named: 'body'),
      ),
    ).thenAnswer((inv) async {
      final cid = inv.namedArguments[#clientMessageId]! as String;
      final body = inv.namedArguments[#body]! as String;
      sent.add(cid);
      return await answer(cid, body, sent.length);
    });
    return sent;
  }

  Result<ChatMessage, AppFailure> echo(String cid, String body) => Ok(
    _serverMessage(
      id: 'srv-$cid',
      body: body,
      createdAt: currentTime,
      clientMessageId: cid,
      senderId: _myUserId,
    ),
  );

  setUp(() {
    repo = _MockChatRepository();
    outbox = InMemoryOutboxStore();
    incomingController = StreamController<ChatMessage>.broadcast();
    reconnectedController = StreamController<void>.broadcast();
    idCounter = 0;
    currentTime = DateTime.utc(2026, 12, 18, 12);
  });

  tearDown(() async {
    await incomingController.close();
    await reconnectedController.close();
  });

  group('ChatBloc', () {
    test(
      'load fetches first page and flushes queued outbox oldest first',
      () async {
        final t1 = DateTime.utc(2026, 12, 18, 11, 50);
        final t2 = DateTime.utc(2026, 12, 18, 11, 55);
        final t3 = DateTime.utc(2026, 12, 18, 11, 56);

        await outbox.enqueue(
          _groupId,
          OutboxEntry(
            clientMessageId: 'old-1',
            body: 'First offline',
            createdAt: t2,
          ),
        );
        await outbox.enqueue(
          _groupId,
          OutboxEntry(
            clientMessageId: 'old-2',
            body: 'Second offline',
            createdAt: t3,
          ),
        );

        when(() => repo.listMessages(_groupId)).thenAnswer(
          (_) async => Ok(
            ChatMessagePage(
              items: [_serverMessage(id: 'm-1', body: 'Hi', createdAt: t1)],
              nextBefore: 'm-1',
            ),
          ),
        );

        final sentOrder = stubSends(
          (cid, body, _) => Ok(
            _serverMessage(
              id: 'srv-$cid',
              body: body,
              createdAt: cid == 'old-1' ? t2 : t3,
              clientMessageId: cid,
              senderId: _myUserId,
            ),
          ),
        );

        final bloc = buildBloc()..add(const ChatEvent.load());
        await Future<void>.delayed(const Duration(milliseconds: 50));

        expect(sentOrder, ['old-1', 'old-2']);
        expect(await outbox.list(_groupId), isEmpty);
        expect(bloc.state.messages, hasLength(3));
        expect(
          bloc.state.messages.every(
            (m) => m.delivery == ChatMessageDelivery.sent,
          ),
          isTrue,
        );
        expect(bloc.state.hasMore, isTrue);
        expect(bloc.state.nextBefore, 'm-1');

        await bloc.close();
      },
    );

    test(
      'send trims body, ignores empty or >1000 chars, transitions pending to '
      'sent on matching clientMessageId',
      () async {
        when(() => repo.listMessages(_groupId))
            .thenAnswer((_) async => const Ok(ChatMessagePage(items: [])));
        when(
          () => repo.sendMessage(
            _groupId,
            clientMessageId: 'client-id-1',
            body: 'I am at the gate',
          ),
        ).thenAnswer((_) async {
          return Ok(
            _serverMessage(
              id: 'srv-1',
              body: 'I am at the gate',
              createdAt: currentTime,
              clientMessageId: 'client-id-1',
              senderId: _myUserId,
            ),
          );
        });

        final bloc = buildBloc();
        final states = <ChatState>[];
        final sub = bloc.stream.listen(states.add);

        bloc
          ..add(const ChatEvent.send('   '))
          ..add(ChatEvent.send('a' * 1001))
          ..add(const ChatEvent.send('  I am at the gate  '));

        await Future<void>.delayed(const Duration(milliseconds: 50));

        // First emitted state has optimistic pending message; second has sent.
        expect(states, hasLength(2));
        expect(states[0].messages.single.delivery, ChatMessageDelivery.pending);
        expect(states[0].messages.single.clientMessageId, 'client-id-1');
        expect(states[0].messages.single.body, 'I am at the gate');

        expect(states[1].messages.single.delivery, ChatMessageDelivery.sent);
        expect(states[1].messages.single.id, 'srv-1');
        expect(await outbox.list(_groupId), isEmpty);

        await sub.cancel();
        await bloc.close();
      },
    );

    test('quickReply delegates to send', () async {
      when(
        () => repo.sendMessage(
          _groupId,
          clientMessageId: 'client-id-1',
          body: 'On my way',
        ),
      ).thenAnswer(
        (_) async => Ok(
          _serverMessage(
            id: 'srv-qr',
            body: 'On my way',
            createdAt: currentTime,
            clientMessageId: 'client-id-1',
            senderId: _myUserId,
          ),
        ),
      );

      final bloc = buildBloc()..add(const ChatEvent.quickReply('On my way'));
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(bloc.state.messages.single.id, 'srv-qr');
      expect(bloc.state.messages.single.delivery, ChatMessageDelivery.sent);
      await bloc.close();
    });

    test(
      'incoming deduplicates by id and reconciles matching clientMessageId',
      () async {
        when(
          () => repo.sendMessage(
            _groupId,
            clientMessageId: 'client-id-1',
            body: 'Hello',
          ),
        ).thenAnswer((_) async => const Err(NetworkFailure()));

        final bloc = buildBloc()..add(const ChatEvent.send('Hello'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(
          bloc.state.messages.single.delivery,
          ChatMessageDelivery.pending,
        );

        // Incoming arrives via socket with matching clientMessageId.
        final socketMsg = _serverMessage(
          id: 'srv-100',
          body: 'Hello',
          createdAt: currentTime,
          clientMessageId: 'client-id-1',
          senderId: _myUserId,
        );
        incomingController.add(socketMsg);
        await Future<void>.delayed(const Duration(milliseconds: 20));

        expect(bloc.state.messages, hasLength(1));
        expect(bloc.state.messages.single.id, 'srv-100');
        expect(bloc.state.messages.single.delivery, ChatMessageDelivery.sent);
        expect(await outbox.list(_groupId), isEmpty);

        // Duplicate incoming with same id is ignored.
        final statesBefore = bloc.state;
        incomingController.add(socketMsg);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state, equals(statesBefore));

        // Another user's incoming message is inserted in order (newest first).
        final newerMsg = _serverMessage(
          id: 'srv-101',
          body: 'Coming!',
          createdAt: currentTime.add(const Duration(seconds: 5)),
        );
        incomingController.add(newerMsg);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        expect(bloc.state.messages.map((m) => m.id), ['srv-101', 'srv-100']);

        await bloc.close();
      },
    );

    test('offline failure keeps the message pending without a "not sent" error '
        'and reconnect sends it without waiting for the backoff', () async {
      when(() => repo.listMessages(_groupId))
          .thenAnswer((_) async => const Ok(ChatMessagePage(items: [])));
      final sent = stubSends(
        (cid, body, call) =>
            call == 1 ? const Err(NetworkFailure()) : echo(cid, body),
      );

      final bloc = buildBloc()..add(const ChatEvent.send('Offline msg'));
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(bloc.state.messages.single.delivery, ChatMessageDelivery.pending);
      expect(bloc.state.errorKey, isNull);
      final queued = await outbox.list(_groupId);
      expect(queued, hasLength(1));
      expect(queued.single.attempts, 1);

      // The default backoff is 2 s; reconnecting skips it.
      reconnectedController.add(null);
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(sent, ['client-id-1', 'client-id-1']);
      expect(bloc.state.messages.single.delivery, ChatMessageDelivery.sent);
      expect(bloc.state.messages.single.id, 'srv-client-id-1');
      expect(await outbox.list(_groupId), isEmpty);

      await bloc.close();
    });

    test(
      '400 error marks message failed, dequeues, and retryFailed resends it',
      () async {
        var callCount = 0;
        when(
          () => repo.sendMessage(
            _groupId,
            clientMessageId: 'client-id-1',
            body: 'Bad msg',
          ),
        ).thenAnswer((_) async {
          callCount++;
          if (callCount == 1) {
            return const Err(ApiFailure(statusCode: 400, code: 'BAD_REQUEST'));
          }
          return Ok(
            _serverMessage(
              id: 'srv-fixed',
              body: 'Bad msg',
              createdAt: currentTime,
              clientMessageId: 'client-id-1',
              senderId: _myUserId,
            ),
          );
        });

        final bloc = buildBloc()..add(const ChatEvent.send('Bad msg'));
        await Future<void>.delayed(const Duration(milliseconds: 30));

        expect(bloc.state.messages.single.delivery, ChatMessageDelivery.failed);
        expect(bloc.state.errorKey, 'group_chat_failed');
        expect(await outbox.list(_groupId), isEmpty);

        bloc.add(const ChatEvent.retryFailed(clientMessageId: 'client-id-1'));
        await Future<void>.delayed(const Duration(milliseconds: 30));

        expect(bloc.state.messages.single.delivery, ChatMessageDelivery.sent);
        expect(bloc.state.messages.single.id, 'srv-fixed');
        expect(bloc.state.errorKey, isNull);

        await bloc.close();
      },
    );

    test(
      '429 RATE_LIMITED sets group_chat_too_fast and keeps message queued',
      () async {
        when(
          () => repo.sendMessage(
            _groupId,
            clientMessageId: 'client-id-1',
            body: 'Fast msg',
          ),
        ).thenAnswer(
          (_) async =>
              const Err(ApiFailure(statusCode: 429, code: 'RATE_LIMITED')),
        );

        final bloc = buildBloc()..add(const ChatEvent.send('Fast msg'));
        await Future<void>.delayed(const Duration(milliseconds: 30));

        expect(
          bloc.state.messages.single.delivery,
          ChatMessageDelivery.pending,
        );
        expect(bloc.state.errorKey, 'group_chat_too_fast');
        final queued = await outbox.list(_groupId);
        expect(queued, hasLength(1));
        expect(queued.single.attempts, 1);

        await bloc.close();
      },
    );

    test(
      'loadOlder pages with before cursor and stops when nextBefore is null',
      () async {
        final t3 = DateTime.utc(2026, 12, 18, 12, 3);
        final t2 = DateTime.utc(2026, 12, 18, 12, 2);
        final t1 = DateTime.utc(2026, 12, 18, 12, 1);

        when(() => repo.listMessages(_groupId)).thenAnswer(
          (_) async => Ok(
            ChatMessagePage(
              items: [_serverMessage(id: 'm3', body: '3', createdAt: t3)],
              nextBefore: 'm3',
            ),
          ),
        );
        when(() => repo.listMessages(_groupId, before: 'm3')).thenAnswer(
          (_) async => Ok(
            ChatMessagePage(
              items: [_serverMessage(id: 'm2', body: '2', createdAt: t2)],
              nextBefore: 'm2',
            ),
          ),
        );
        when(() => repo.listMessages(_groupId, before: 'm2')).thenAnswer(
          (_) async => Ok(
            ChatMessagePage(
              items: [_serverMessage(id: 'm1', body: '1', createdAt: t1)],
            ),
          ),
        );

        final bloc = buildBloc()..add(const ChatEvent.load());
        await Future<void>.delayed(const Duration(milliseconds: 30));
        expect(bloc.state.hasMore, isTrue);

        bloc.add(const ChatEvent.loadOlder());
        await Future<void>.delayed(const Duration(milliseconds: 30));
        expect(bloc.state.messages.map((m) => m.id), ['m3', 'm2']);
        expect(bloc.state.hasMore, isTrue);

        bloc.add(const ChatEvent.loadOlder());
        await Future<void>.delayed(const Duration(milliseconds: 30));
        expect(bloc.state.messages.map((m) => m.id), ['m3', 'm2', 'm1']);
        expect(bloc.state.hasMore, isFalse);

        // Subsequent loadOlder is a no-op because hasMore is false.
        bloc.add(const ChatEvent.loadOlder());
        await Future<void>.delayed(const Duration(milliseconds: 30));
        verify(() => repo.listMessages(_groupId)).called(1);
        verify(() => repo.listMessages(_groupId, before: 'm3')).called(1);
        verify(() => repo.listMessages(_groupId, before: 'm2')).called(1);
        verifyNoMoreInteractions(repo);

        await bloc.close();
      },
    );

    blocTest<ChatBloc, ChatState>(
      'load failure keeps queued outbox entries and does not say "not sent"',
      build: () {
        when(() => repo.listMessages(_groupId))
            .thenAnswer((_) async => const Err(NetworkFailure()));
        // Still offline: the drain after the load fails too and backs off.
        when(
          () => repo.sendMessage(
            _groupId,
            clientMessageId: any(named: 'clientMessageId'),
            body: any(named: 'body'),
          ),
        ).thenAnswer((_) async => const Err(NetworkFailure()));
        return buildBloc();
      },
      setUp: () async {
        await outbox.enqueue(
          _groupId,
          OutboxEntry(
            clientMessageId: 'offline-1',
            body: 'Queued',
            createdAt: currentTime,
          ),
        );
      },
      act: (bloc) => bloc.add(const ChatEvent.load()),
      wait: const Duration(milliseconds: 30),
      expect: () => [
        isA<ChatState>().having((s) => s.isLoading, 'isLoading', isTrue),
        isA<ChatState>()
            .having((s) => s.isLoading, 'isLoading', isFalse)
            .having((s) => s.errorKey, 'errorKey', isNull)
            .having((s) => s.failure, 'failure', isA<NetworkFailure>())
            .having((s) => s.messages.length, 'messages.length', 1)
            .having(
              (s) => s.messages.first.delivery,
              'delivery',
              ChatMessageDelivery.pending,
            ),
      ],
      verify: (_) => verify(
        () => repo.sendMessage(
          _groupId,
          clientMessageId: 'offline-1',
          body: 'Queued',
        ),
      ).called(1),
    );

    test('entries given up on before a restart load as failed and are not '
        'resent until retried', () async {
      await outbox.enqueue(
        _groupId,
        OutboxEntry(
          clientMessageId: 'tired-1',
          body: 'Gave up',
          createdAt: currentTime,
          attempts: 3,
        ),
      );
      when(() => repo.listMessages(_groupId))
          .thenAnswer((_) async => const Ok(ChatMessagePage(items: [])));
      final sent = stubSends((cid, body, _) => echo(cid, body));

      final bloc = buildBloc()..add(const ChatEvent.load());
      await pumpEventQueue();

      expect(bloc.state.messages.single.delivery, ChatMessageDelivery.failed);
      expect(sent, isEmpty);

      bloc.add(const ChatEvent.retryFailed());
      await pumpEventQueue();

      expect(sent, ['tired-1']);
      expect(bloc.state.messages.single.id, 'srv-tired-1');
      expect(await outbox.list(_groupId), isEmpty);
      await bloc.close();
    });
  });

  group('ChatBloc reconnect', () {
    test(
      'messages given up on while offline go out after a reconnect',
      () async {
        await outbox.enqueue(
          _groupId,
          OutboxEntry(
            clientMessageId: 'tired-1',
            body: 'Gave up',
            createdAt: currentTime,
            attempts: 3,
          ),
        );
        when(() => repo.listMessages(_groupId))
            .thenAnswer((_) async => const Ok(ChatMessagePage(items: [])));
        final sent = stubSends((cid, body, _) => echo(cid, body));
        final bloc = buildBloc()..add(const ChatEvent.load());
        await pumpEventQueue();
        expect(sent, isEmpty);

        bloc.add(const ChatEvent.reconnected());
        await pumpEventQueue();

        expect(sent, ['tired-1']);
        expect(bloc.state.messages.single.delivery, ChatMessageDelivery.sent);
        expect(await outbox.list(_groupId), isEmpty);
        await bloc.close();
      },
    );

    final t1 = DateTime.utc(2026, 12, 18, 11, 1);
    final t2 = DateTime.utc(2026, 12, 18, 11, 2);
    final t3 = DateTime.utc(2026, 12, 18, 11, 3);
    final t4 = DateTime.utc(2026, 12, 18, 12, 1);
    final t5 = DateTime.utc(2026, 12, 18, 12, 2);
    ChatMessage server(String id, DateTime at) =>
        _serverMessage(id: id, body: id, createdAt: at);

    test('merges the newest page: adds missed messages and keeps older pages '
        'and pending entries, then drains the outbox', () async {
      var newest = ChatMessagePage(
        items: [server('m3', t3), server('m2', t2)],
        nextBefore: 'm2',
      );
      when(() => repo.listMessages(_groupId))
          .thenAnswer((_) async => Ok(newest));
      when(
        () => repo.listMessages(_groupId, before: 'm2'),
      ).thenAnswer((_) async => Ok(ChatMessagePage(items: [server('m1', t1)])));
      final inFlight = Completer<Result<ChatMessage, AppFailure>>();
      final sent = stubSends(
        (_, _, call) =>
            call == 1 ? const Err(NetworkFailure()) : inFlight.future,
      );

      final bloc = buildBloc()..add(const ChatEvent.load());
      await pumpEventQueue();
      bloc.add(const ChatEvent.loadOlder());
      await pumpEventQueue();
      bloc.add(const ChatEvent.send('Pending'));
      await pumpEventQueue();
      expect(bloc.state.messages.map((m) => m.id), [
        'client-id-1',
        'm3',
        'm2',
        'm1',
      ]);
      expect(bloc.state.hasMore, isFalse);

      newest = ChatMessagePage(
        items: [server('m5', t5), server('m4', t4), server('m3', t3)],
        nextBefore: 'm3',
      );
      reconnectedController.add(null);
      await pumpEventQueue();

      expect(bloc.state.messages.map((m) => m.id), [
        'm5',
        'm4',
        'client-id-1',
        'm3',
        'm2',
        'm1',
      ]);
      expect(bloc.state.messages[2].delivery, ChatMessageDelivery.pending);
      // Older pages were already loaded, so the paging cursor is kept.
      expect(bloc.state.hasMore, isFalse);
      expect(sent, ['client-id-1', 'client-id-1']);

      inFlight.complete(echo('client-id-1', 'Pending'));
      await pumpEventQueue();
      expect(bloc.state.messages[2].id, 'srv-client-id-1');
      expect(bloc.state.messages[2].delivery, ChatMessageDelivery.sent);
      await bloc.close();
    });

    test('restarts paging when more than a page was missed', () async {
      var newest = ChatMessagePage(items: [server('m2', t2), server('m1', t1)]);
      when(() => repo.listMessages(_groupId))
          .thenAnswer((_) async => Ok(newest));

      final bloc = buildBloc()..add(const ChatEvent.load());
      await pumpEventQueue();
      expect(bloc.state.hasMore, isFalse);

      newest = ChatMessagePage(
        items: [server('m9', t5), server('m8', t4)],
        nextBefore: 'm8',
      );
      bloc.add(const ChatEvent.reconnected());
      await pumpEventQueue();

      expect(bloc.state.messages.map((m) => m.id), ['m9', 'm8']);
      expect(bloc.state.hasMore, isTrue);
      expect(bloc.state.nextBefore, 'm8');
      await bloc.close();
    });
  });

  group('ChatBloc outbox queue', () {
    test('a new message waits behind an older queued one (FIFO)', () async {
      await outbox.enqueue(
        _groupId,
        OutboxEntry(
          clientMessageId: 'old-1',
          body: 'Older',
          createdAt: currentTime.subtract(const Duration(minutes: 1)),
        ),
      );
      final sent = stubSends((cid, body, _) => echo(cid, body));

      final bloc = buildBloc()..add(const ChatEvent.send('Newer'));
      await pumpEventQueue();

      expect(sent, ['old-1', 'client-id-1']);
      expect(await outbox.list(_groupId), isEmpty);
      await bloc.close();
    });

    test('a message sent during a backoff is not sent before the waiting '
        'one', () {
      fakeAsync((async) {
        final sent = stubSends(
          (cid, body, call) =>
              call == 1 ? const Err(NetworkFailure()) : echo(cid, body),
        );
        final bloc = buildBloc(withStreams: false)
          ..add(const ChatEvent.send('First'));
        async.flushMicrotasks();
        expect(sent, ['client-id-1']);

        async.elapse(const Duration(seconds: 1));
        bloc.add(const ChatEvent.send('Second'));
        async.flushMicrotasks();
        expect(sent, ['client-id-1'], reason: 'Second waits for the backoff');
        expect(
          bloc.state.messages.map((m) => m.delivery),
          everyElement(ChatMessageDelivery.pending),
        );

        async.elapse(const Duration(seconds: 1));
        expect(sent, ['client-id-1', 'client-id-1', 'client-id-2']);
        expect(
          bloc.state.messages.map((m) => m.delivery),
          everyElement(ChatMessageDelivery.sent),
        );

        unawaited(bloc.close());
        async.flushMicrotasks();
      });
    });

    test('a transient failure retries after 2 s and 5 s, then is marked failed '
        'after 3 attempts', () {
      fakeAsync((async) {
        final sent = stubSends((_, _, _) => const Err(NetworkFailure()));
        final bloc = buildBloc(withStreams: false)
          ..add(const ChatEvent.send('Hello'));
        async.flushMicrotasks();
        expect(sent, hasLength(1));
        expect(
          bloc.state.messages.single.delivery,
          ChatMessageDelivery.pending,
        );
        expect(bloc.state.errorKey, isNull);

        async.elapse(const Duration(milliseconds: 1999));
        expect(sent, hasLength(1));
        async.elapse(const Duration(milliseconds: 1));
        expect(sent, hasLength(2));
        expect(
          bloc.state.messages.single.delivery,
          ChatMessageDelivery.pending,
        );
        expect(bloc.state.errorKey, isNull);

        async.elapse(const Duration(milliseconds: 4999));
        expect(sent, hasLength(2));
        async.elapse(const Duration(milliseconds: 1));
        expect(sent, hasLength(3));
        expect(bloc.state.messages.single.delivery, ChatMessageDelivery.failed);
        expect(bloc.state.errorKey, 'group_chat_failed');
        expect(async.pendingTimers, isEmpty);

        // Kept in the outbox for a manual retry, but no longer retried.
        async.elapse(const Duration(minutes: 1));
        expect(sent, hasLength(3));
        final queued = <OutboxEntry>[];
        unawaited(outbox.list(_groupId).then(queued.addAll));
        async.flushMicrotasks();
        expect(queued.single.attempts, 3);

        unawaited(bloc.close());
        async.flushMicrotasks();
      });
    });

    test('a 429 waits at least 15 s and honours a longer retryAfterS', () {
      fakeAsync((async) {
        final sent = stubSends(
          (cid, body, call) => switch (call) {
            1 => const Err(ApiFailure(statusCode: 429, code: 'RATE_LIMITED')),
            2 => const Err(
              ApiFailure(
                statusCode: 429,
                code: 'RATE_LIMITED',
                details: {'retryAfterS': 40},
              ),
            ),
            _ => echo(cid, body),
          },
        );
        final bloc = buildBloc(withStreams: false)
          ..add(const ChatEvent.send('Fast'));
        async.flushMicrotasks();
        expect(bloc.state.errorKey, 'group_chat_too_fast');

        async.elapse(const Duration(milliseconds: 14999));
        expect(sent, hasLength(1));
        async.elapse(const Duration(milliseconds: 1));
        expect(sent, hasLength(2));

        async.elapse(const Duration(milliseconds: 39999));
        expect(sent, hasLength(2));
        async.elapse(const Duration(milliseconds: 1));
        expect(sent, hasLength(3));
        expect(bloc.state.messages.single.delivery, ChatMessageDelivery.sent);

        unawaited(bloc.close());
        async.flushMicrotasks();
      });
    });

    test('retryFailed re-sends a stuck pending entry right away, even one the '
        'outbox lost', () async {
      final sent = stubSends(
        (cid, body, call) =>
            call == 1 ? const Err(NetworkFailure()) : echo(cid, body),
      );
      final bloc = buildBloc()..add(const ChatEvent.send('Stuck'));
      await pumpEventQueue();
      expect(bloc.state.messages.single.delivery, ChatMessageDelivery.pending);
      // Simulate the entry being dropped from the outbox (e.g. the cap).
      await outbox.clearGroup(_groupId);

      // The 2 s backoff is still running; the retry does not wait for it.
      bloc.add(const ChatEvent.retryFailed());
      await pumpEventQueue();

      expect(sent, ['client-id-1', 'client-id-1']);
      expect(bloc.state.messages.single.delivery, ChatMessageDelivery.sent);
      expect(await outbox.list(_groupId), isEmpty);
      await bloc.close();
    });

    test('an incoming message is rendered while a send is in flight', () async {
      final inFlight = Completer<Result<ChatMessage, AppFailure>>();
      stubSends((_, _, _) => inFlight.future);

      final bloc = buildBloc()..add(const ChatEvent.send('Slow'));
      await pumpEventQueue();
      expect(bloc.state.messages.single.delivery, ChatMessageDelivery.pending);

      incomingController.add(
        _serverMessage(
          id: 'srv-other',
          body: 'Meanwhile',
          createdAt: currentTime.add(const Duration(seconds: 1)),
        ),
      );
      await pumpEventQueue();

      expect(bloc.state.messages.map((m) => m.id), [
        'srv-other',
        'client-id-1',
      ]);
      expect(bloc.state.messages[1].delivery, ChatMessageDelivery.pending);

      inFlight.complete(echo('client-id-1', 'Slow'));
      await pumpEventQueue();
      expect(bloc.state.messages.map((m) => m.id), [
        'srv-other',
        'srv-client-id-1',
      ]);
      await bloc.close();
    });

    test('groupEnded clears the outbox, drops unsent messages, stops retries '
        'and ignores later sends', () {
      fakeAsync((async) {
        final sent = stubSends((_, _, _) => const Err(NetworkFailure()));
        final bloc = buildBloc(withStreams: false)
          ..add(
            ChatEvent.incoming(
              _serverMessage(
                id: 'srv-kept',
                body: 'Kept',
                createdAt: currentTime,
              ),
            ),
          )
          ..add(const ChatEvent.send('Unsent'));
        async.flushMicrotasks();
        expect(sent, hasLength(1));
        expect(async.pendingTimers, hasLength(1));

        bloc.add(const ChatEvent.groupEnded());
        async.flushMicrotasks();

        expect(bloc.state.messages.map((m) => m.id), ['srv-kept']);
        expect(bloc.state.errorKey, isNull);
        expect(async.pendingTimers, isEmpty);
        final queued = <OutboxEntry>[];
        unawaited(outbox.list(_groupId).then(queued.addAll));
        async.flushMicrotasks();
        expect(queued, isEmpty);

        bloc
          ..add(const ChatEvent.send('After end'))
          ..add(const ChatEvent.retryFailed());
        async
          ..flushMicrotasks()
          ..elapse(const Duration(minutes: 1));
        expect(sent, hasLength(1));
        expect(bloc.state.messages.map((m) => m.id), ['srv-kept']);

        unawaited(bloc.close());
        async.flushMicrotasks();
      });
    });

    test('close cancels a pending retry', () {
      fakeAsync((async) {
        stubSends((_, _, _) => const Err(NetworkFailure()));
        final bloc = buildBloc(withStreams: false)
          ..add(const ChatEvent.send('Hello'));
        async.flushMicrotasks();
        expect(async.pendingTimers, hasLength(1));

        unawaited(bloc.close());
        async.flushMicrotasks();
        expect(async.pendingTimers, isEmpty);
      });
    });
  });
}

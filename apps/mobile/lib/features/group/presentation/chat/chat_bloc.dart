import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/group/domain/chat_message.dart';
import 'package:nearbae/features/group/domain/chat_outbox.dart';
import 'package:nearbae/features/group/domain/chat_repository.dart';
import 'package:nearbae/features/group/presentation/chat/chat_retry_policy.dart';
import 'package:nearbae/features/group/presentation/chat/chat_thread.dart';

part 'chat_bloc.freezed.dart';
part 'chat_event.dart';
part 'chat_state.dart';

/// Maximum allowed trimmed character length for a chat message.
const int maxChatMessageLength = 1000;

const String _failedKey = 'group_chat_failed';
const String _tooFastKey = 'group_chat_too_fast';

/// What the outbox drain does after one entry.
enum _Next { proceed, wait }

/// Group chat: history paging, optimistic sends through a persistent outbox,
/// realtime messages and reconnect catch-up.
///
/// Reads, realtime messages and reconnect merges never wait behind a slow
/// send. Every network send happens in the [ChatFlushRequested] drain, which
/// runs one at a time and sends the outbox oldest-first (FIFO). A transient
/// failure (offline, server waking, 5xx, 429) closes a retry gate for a
/// backoff from [ChatRetryPolicy]; nothing overtakes the waiting message,
/// and it is marked failed after [ChatRetryPolicy.maxAttempts] attempts.
/// Every emit merges into the current state.
final class ChatBloc extends Bloc<ChatEvent, ChatState> {
  /// Creates a [ChatBloc] for a group.
  new({
    required this._chatRepository,
    required this._outboxStore,
    required this._groupId,
    required this._myUserId,
    required Stream<ChatMessage> incoming,
    required Stream<void> reconnected,
    String Function()? idGenerator,
    DateTime Function()? clock,
    this._retryPolicy = const ChatRetryPolicy(),
  }) : _idGenerator = idGenerator ?? generateClientMessageId,
       _clock = clock ?? DateTime.now,
       super(const ChatState()) {
    on<ChatLoad>(_onLoad, transformer: restartable());
    on<ChatLoadOlder>(_onLoadOlder, transformer: droppable());
    on<ChatReconnected>(_onReconnected, transformer: restartable());
    on<ChatIncoming>(_onIncoming);
    on<ChatSend>((event, emit) => _onCompose(event.body, emit));
    on<ChatQuickReply>((event, emit) => _onCompose(event.body, emit));
    on<ChatRetryFailed>(_onRetryFailed, transformer: sequential());
    on<ChatGroupEnded>(_onGroupEnded, transformer: droppable());
    on<ChatFlushRequested>(_onFlush, transformer: sequential());
    _incomingSub = incoming.listen(
      (message) => add(ChatEvent.incoming(message)),
    );
    _reconnectedSub = reconnected.listen(
      (_) => add(const ChatEvent.reconnected()),
    );
  }

  final ChatRepository _chatRepository;
  final OutboxStore _outboxStore;
  final String _groupId;
  final String _myUserId;
  final String Function() _idGenerator;
  final DateTime Function() _clock;
  final ChatRetryPolicy _retryPolicy;

  late final StreamSubscription<ChatMessage> _incomingSub;
  late final StreamSubscription<void> _reconnectedSub;

  /// Pending while the outbox backs off after a transient failure; when it
  /// fires it requests a drain.
  Timer? _retryTimer;
  bool _retryWaitsForRateLimit = false;
  bool _ended = false;
  bool _closing = false;

  @override
  Future<void> close() async {
    _closing = true;
    _cancelRetryTimer();
    await _incomingSub.cancel();
    await _reconnectedSub.cancel();
    await super.close();
  }

  Future<void> _onLoad(ChatLoad event, Emitter<ChatState> emit) async {
    emit(state.copyWith(isLoading: true, failure: null));
    final result = await _chatRepository.listMessages(_groupId);
    if (emit.isDone) return;
    final queued = await _outboxStore.list(_groupId);
    if (emit.isDone) return;

    switch (result) {
      case Ok<ChatMessagePage, AppFailure>(:final value):
        emit(
          _withNewestPage(
            state,
            value,
            queued,
          ).copyWith(isLoading: false, failure: null),
        );
        await _dropDelivered(value, queued);
      case Err<ChatMessagePage, AppFailure>(:final error):
        // Not a "not sent" problem: the thread shows the error itself.
        emit(
          state.copyWith(
            messages: addMissingLocal(state.messages, queued.map(_local)),
            isLoading: false,
            failure: error,
          ),
        );
    }
    if (!emit.isDone) _requestFlush();
  }

  Future<void> _onLoadOlder(
    ChatLoadOlder event,
    Emitter<ChatState> emit,
  ) async {
    final before = state.nextBefore;
    if (!state.hasMore || state.isLoadingOlder || before == null) return;

    emit(state.copyWith(isLoadingOlder: true));
    final result = await _chatRepository.listMessages(_groupId, before: before);
    if (emit.isDone) return;

    switch (result) {
      case Ok<ChatMessagePage, AppFailure>(:final value)
          when state.nextBefore == before:
        emit(
          state.copyWith(
            messages: mergeServerMessages(state.messages, value.items),
            isLoadingOlder: false,
            hasMore: _hasMoreAfter(value),
            nextBefore: value.nextBefore,
          ),
        );
      case Ok<ChatMessagePage, AppFailure>():
        // A reconnect reset the cursor meanwhile; this page no longer joins.
        emit(state.copyWith(isLoadingOlder: false));
      case Err<ChatMessagePage, AppFailure>(:final error):
        emit(state.copyWith(isLoadingOlder: false, failure: error));
    }
  }

  Future<void> _onReconnected(
    ChatReconnected event,
    Emitter<ChatState> emit,
  ) async {
    if (_ended) return;
    final result = await _chatRepository.listMessages(_groupId);
    if (emit.isDone || _ended) return;

    if (result case Ok<ChatMessagePage, AppFailure>(:final value)) {
      final queued = await _outboxStore.list(_groupId);
      if (emit.isDone || _ended) return;
      emit(_withNewestPage(state, value, queued));
      await _dropDelivered(value, queued);
      if (emit.isDone || _ended) return;
      await _reviveGivenUp(emit);
      if (emit.isDone || _ended) return;
    }
    // Back online: an offline backoff need not run out, a rate limit must.
    if (!_retryWaitsForRateLimit) _cancelRetryTimer();
    _requestFlush();
  }

  /// Messages given up on while offline get fresh attempts once the server
  /// is reachable again (ADR 0034: unsent messages go out after reconnect).
  Future<void> _reviveGivenUp(Emitter<ChatState> emit) async {
    final givenUp = [
      for (final entry in await _outboxStore.list(_groupId))
        if (_retryPolicy.isExhausted(entry.attempts)) entry,
    ];
    if (givenUp.isEmpty || emit.isDone || _ended) return;
    emit(
      state.copyWith(
        messages: withLocalDelivery(state.messages, {
          for (final entry in givenUp) entry.clientMessageId,
        }, ChatMessageDelivery.pending),
        errorKey: null,
      ),
    );
    for (final entry in givenUp) {
      await _outboxStore.enqueue(_groupId, entry.copyWith(attempts: 0));
    }
  }

  Future<void> _onIncoming(ChatIncoming event, Emitter<ChatState> emit) async {
    final message = event.message;
    emit(
      state.copyWith(messages: mergeServerMessages(state.messages, [message])),
    );
    final clientMessageId = message.clientMessageId;
    if (clientMessageId != null) {
      await _outboxStore.remove(_groupId, clientMessageId);
    }
  }

  Future<void> _onCompose(String body, Emitter<ChatState> emit) async {
    final trimmed = body.trim();
    if (_ended ||
        trimmed.isEmpty ||
        trimmed.runes.length > maxChatMessageLength) {
      return;
    }
    final entry = OutboxEntry(
      clientMessageId: _idGenerator(),
      body: trimmed,
      createdAt: _clock(),
    );
    emit(
      state.copyWith(
        messages: addMissingLocal(state.messages, [_local(entry)]),
        errorKey: null,
        failure: null,
      ),
    );
    await _outboxStore.enqueue(_groupId, entry);
    if (!emit.isDone) _requestFlush();
  }

  Future<void> _onRetryFailed(
    ChatRetryFailed event,
    Emitter<ChatState> emit,
  ) async {
    if (_ended) return;
    final stored = await _outboxStore.list(_groupId);
    if (emit.isDone || _ended) return;

    final only = event.clientMessageId;
    bool matches(String key) => only == null || key == only;
    final unsent = [
      for (final m in state.messages)
        if (m.delivery != ChatMessageDelivery.sent &&
            matches(localMessageKey(m)))
          m,
    ];
    final queued = [
      for (final e in stored)
        if (matches(e.clientMessageId)) e,
    ];
    if (unsent.isEmpty && queued.isEmpty) return;

    _cancelRetryTimer();
    emit(
      state.copyWith(
        messages: withLocalDelivery(state.messages, {
          for (final m in unsent) localMessageKey(m),
        }, ChatMessageDelivery.pending),
        errorKey: null,
      ),
    );
    // Fresh attempts; queued entries keep their FIFO position and messages
    // the outbox dropped (permanent failures) go to its end.
    final queuedIds = {for (final e in queued) e.clientMessageId};
    for (final entry in queued) {
      await _outboxStore.enqueue(_groupId, entry.copyWith(attempts: 0));
    }
    for (final m in unsent) {
      if (queuedIds.contains(localMessageKey(m))) continue;
      await _outboxStore.enqueue(
        _groupId,
        OutboxEntry(
          clientMessageId: localMessageKey(m),
          body: m.body,
          createdAt: m.createdAt,
        ),
      );
    }
    if (!emit.isDone) _requestFlush();
  }

  Future<void> _onGroupEnded(
    ChatGroupEnded event,
    Emitter<ChatState> emit,
  ) async {
    if (_ended) return;
    _ended = true;
    _cancelRetryTimer();
    emit(
      state.copyWith(
        messages: withoutUnsent(state.messages),
        errorKey: null,
        failure: null,
      ),
    );
    await _outboxStore.clearGroup(_groupId);
  }

  /// Sends queued entries oldest-first, skipping ones already given up on,
  /// and stops at the first entry that must wait for its backoff.
  Future<void> _onFlush(
    ChatFlushRequested event,
    Emitter<ChatState> emit,
  ) async {
    if (_ended || _retryTimer != null) return;
    final snapshot = await _outboxStore.list(_groupId);
    for (final queued in snapshot) {
      if (emit.isDone || _ended || _closing) return;
      // Re-read: an echo may have delivered it or a retry reset it meanwhile.
      final entry = await _queuedEntry(queued.clientMessageId);
      if (entry == null || _retryPolicy.isExhausted(entry.attempts)) continue;
      if (await _sendEntry(entry, emit) == _Next.wait) return;
    }
  }

  Future<_Next> _sendEntry(OutboxEntry entry, Emitter<ChatState> emit) async {
    final result = await _chatRepository.sendMessage(
      _groupId,
      clientMessageId: entry.clientMessageId,
      body: entry.body,
    );

    switch (result) {
      case Ok<ChatMessage, AppFailure>(:final value):
        await _outboxStore.remove(_groupId, entry.clientMessageId);
        if (emit.isDone) return _Next.wait;
        emit(
          state.copyWith(
            messages: mergeServerMessages(state.messages, [value]),
            errorKey: null,
            failure: null,
          ),
        );
        return _Next.proceed;

      case Err<ChatMessage, AppFailure>(:final error):
        final queued = await _queuedEntry(entry.clientMessageId);
        if (emit.isDone || _ended) return _Next.wait;
        // Delivered meanwhile (socket echo or reconnect merge): not a failure.
        if (queued == null) return _Next.proceed;

        if (isPermanentSendFailure(error)) {
          await _outboxStore.remove(_groupId, entry.clientMessageId);
          _markFailed(queued, error, emit);
          return _Next.proceed;
        }

        await _outboxStore.incrementAttempts(_groupId, entry.clientMessageId);
        final attempts = queued.attempts + 1;
        if (_retryPolicy.isExhausted(attempts)) {
          // Stays in the outbox (survives restarts) until a manual retry.
          _markFailed(queued.copyWith(attempts: attempts), error, emit);
          return _Next.proceed;
        }

        final rateLimited = isRateLimitedFailure(error);
        _scheduleRetry(
          _retryPolicy.delayAfter(attempts, error),
          rateLimited: rateLimited,
        );
        if (!emit.isDone) {
          // Still pending and retrying: never say "not sent" here.
          emit(
            state.copyWith(
              errorKey: rateLimited ? _tooFastKey : null,
              failure: error,
            ),
          );
        }
        return _Next.wait;
    }
  }

  void _markFailed(
    OutboxEntry entry,
    AppFailure error,
    Emitter<ChatState> emit,
  ) {
    if (emit.isDone) return;
    final withEntry = addMissingLocal(state.messages, [_local(entry)]);
    emit(
      state.copyWith(
        messages: withLocalDelivery(withEntry, {
          entry.clientMessageId,
        }, ChatMessageDelivery.failed),
        errorKey: _failedKey,
        failure: error,
      ),
    );
  }

  /// [current] with the newest server [page] and the [queued] outbox merged
  /// in; never drops loaded older pages or local pending/failed messages.
  ///
  /// When the page does not reach the loaded messages (more than a page was
  /// missed), the messages before the gap are dropped and paging restarts
  /// from the page's cursor.
  ChatState _withNewestPage(
    ChatState current,
    ChatMessagePage page,
    List<OutboxEntry> queued,
  ) {
    final knownServerIds = {
      for (final m in current.messages)
        if (m.delivery == ChatMessageDelivery.sent) m.id,
    };
    final hasGap =
        knownServerIds.isNotEmpty &&
        page.nextBefore != null &&
        page.items.isNotEmpty &&
        !page.items.any((m) => knownServerIds.contains(m.id));
    final restartPaging = knownServerIds.isEmpty || hasGap;

    var base = current.messages;
    if (hasGap) {
      final oldest = page.items
          .map((m) => m.createdAt)
          .reduce((a, b) => a.isBefore(b) ? a : b);
      base = [
        for (final m in base)
          if (m.delivery != ChatMessageDelivery.sent ||
              !m.createdAt.isBefore(oldest))
            m,
      ];
    }

    final delivered = _clientIdsOf(page);
    final local = [
      for (final entry in queued)
        if (!delivered.contains(entry.clientMessageId)) _local(entry),
    ];
    return current.copyWith(
      messages: addMissingLocal(mergeServerMessages(base, page.items), local),
      hasMore: restartPaging ? _hasMoreAfter(page) : current.hasMore,
      nextBefore: restartPaging ? page.nextBefore : current.nextBefore,
    );
  }

  /// Removes outbox entries the server [page] shows as delivered.
  Future<void> _dropDelivered(
    ChatMessagePage page,
    List<OutboxEntry> queued,
  ) async {
    final delivered = _clientIdsOf(page);
    for (final entry in queued) {
      if (delivered.contains(entry.clientMessageId)) {
        await _outboxStore.remove(_groupId, entry.clientMessageId);
      }
    }
  }

  Future<OutboxEntry?> _queuedEntry(String clientMessageId) async {
    for (final entry in await _outboxStore.list(_groupId)) {
      if (entry.clientMessageId == clientMessageId) return entry;
    }
    return null;
  }

  void _scheduleRetry(Duration delay, {required bool rateLimited}) {
    if (_closing || _ended) return;
    _retryTimer?.cancel();
    _retryWaitsForRateLimit = rateLimited;
    _retryTimer = Timer(delay, () {
      _retryTimer = null;
      _requestFlush();
    });
  }

  void _cancelRetryTimer() {
    _retryTimer?.cancel();
    _retryTimer = null;
  }

  void _requestFlush() {
    if (_closing || _ended || isClosed) return;
    add(const ChatEvent.flushRequested());
  }

  /// The local (pending, or failed once given up on) copy of [entry].
  ChatMessage _local(OutboxEntry entry) => ChatMessage(
    id: entry.clientMessageId,
    type: ChatMessageType.text,
    body: entry.body,
    createdAt: entry.createdAt,
    clientMessageId: entry.clientMessageId,
    senderId: _myUserId,
    delivery: _retryPolicy.isExhausted(entry.attempts)
        ? ChatMessageDelivery.failed
        : ChatMessageDelivery.pending,
  );

  static Set<String> _clientIdsOf(ChatMessagePage page) => {
    for (final m in page.items)
      if (m.clientMessageId case final String id) id,
  };

  static bool _hasMoreAfter(ChatMessagePage page) =>
      page.nextBefore != null && page.items.isNotEmpty;
}

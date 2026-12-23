// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

part of 'chat_bloc.dart';

/// Events handled by [ChatBloc].
@Freezed(copyWith: false)
sealed class ChatEvent with _$ChatEvent {
  /// Loads the newest page, shows queued outbox entries and drains the
  /// outbox.
  const factory ChatEvent.load() = ChatLoad;

  /// Loads the next older page of messages using the current `before` cursor.
  const factory ChatEvent.loadOlder() = ChatLoadOlder;

  /// Sends a text message (trimmed, 1–1000 characters). It shows at once as
  /// pending and is queued behind any older unsent message (FIFO).
  const factory ChatEvent.send(String body) = ChatSend;

  /// Sends a quick-reply text message (equivalent to [ChatEvent.send]).
  const factory ChatEvent.quickReply(String body) = ChatQuickReply;

  /// Sends failed and stuck pending messages again right away: the one keyed
  /// by [clientMessageId], or all of them when it is `null`.
  const factory ChatEvent.retryFailed({String? clientMessageId}) =
      ChatRetryFailed;

  /// Processes an incoming realtime [ChatMessage].
  const factory ChatEvent.incoming(ChatMessage message) = ChatIncoming;

  /// The socket reconnected or the app resumed: merges the newest page into
  /// the thread (catching up on messages missed while offline), then drains
  /// the outbox.
  const factory ChatEvent.reconnected() = ChatReconnected;

  /// The group ended or the user left: drops unsent messages and this
  /// group's outbox, and ignores later sends.
  const factory ChatEvent.groupEnded() = ChatGroupEnded;

  /// Internal: sends queued outbox entries oldest-first. Sends, loads,
  /// reconnects, retries and the backoff timer request it; one drain runs at
  /// a time.
  const factory ChatEvent.flushRequested() = ChatFlushRequested;
}

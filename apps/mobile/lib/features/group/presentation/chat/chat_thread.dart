/// Pure operations on a chat thread kept newest first. Every function returns
/// a new unmodifiable list and never changes its input.
library;

import 'package:nearbae/features/group/domain/chat_message.dart';

/// [messages] sorted newest first (ties broken by id).
List<ChatMessage> sortedNewestFirst(Iterable<ChatMessage> messages) {
  final sorted = List<ChatMessage>.of(messages)
    ..sort((a, b) {
      final byTime = b.createdAt.compareTo(a.createdAt);
      if (byTime != 0) return byTime;
      return b.id.compareTo(a.id);
    });
  return List<ChatMessage>.unmodifiable(sorted);
}

/// [messages] with each server message in [serverMessages] marked sent,
/// replacing every local or older copy that shares its id or
/// `clientMessageId`.
List<ChatMessage> mergeServerMessages(
  List<ChatMessage> messages,
  Iterable<ChatMessage> serverMessages,
) {
  final merged = List<ChatMessage>.of(messages);
  for (final message in serverMessages) {
    merged
      ..removeWhere((m) => isSameChatMessage(m, message))
      ..add(message.copyWith(delivery: ChatMessageDelivery.sent));
  }
  return sortedNewestFirst(merged);
}

/// [messages] plus each message in [local] that the thread does not have
/// yet; a server copy or an existing local copy always wins.
List<ChatMessage> addMissingLocal(
  List<ChatMessage> messages,
  Iterable<ChatMessage> local,
) {
  final merged = List<ChatMessage>.of(messages);
  for (final message in local) {
    if (!merged.any((m) => isSameChatMessage(m, message))) {
      merged.add(message);
    }
  }
  return sortedNewestFirst(merged);
}

/// [messages] with every unsent message keyed by [clientMessageIds] set to
/// [delivery]. Sent messages never change.
List<ChatMessage> withLocalDelivery(
  List<ChatMessage> messages,
  Set<String> clientMessageIds,
  ChatMessageDelivery delivery,
) => sortedNewestFirst([
  for (final m in messages)
    if (m.delivery != ChatMessageDelivery.sent &&
        clientMessageIds.contains(localMessageKey(m)))
      m.copyWith(delivery: delivery)
    else
      m,
]);

/// [messages] without the local (pending or failed) ones.
List<ChatMessage> withoutUnsent(List<ChatMessage> messages) =>
    sortedNewestFirst(
      messages.where((m) => m.delivery == ChatMessageDelivery.sent),
    );

/// Outbox key of a local message (its `clientMessageId`).
String localMessageKey(ChatMessage message) =>
    message.clientMessageId ?? message.id;

/// Whether [a] and [b] are copies of one message: they share an id or a
/// `clientMessageId` (a local copy's id is its `clientMessageId`).
bool isSameChatMessage(ChatMessage a, ChatMessage b) {
  final aClient = a.clientMessageId;
  final bClient = b.clientMessageId;
  return a.id == b.id ||
      (bClient != null && (a.id == bClient || aClient == bClient)) ||
      (aClient != null && b.id == aClient);
}

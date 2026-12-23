// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:freezed_annotation/freezed_annotation.dart';

part 'chat_message.freezed.dart';

/// Kind of chat message in a group thread.
enum ChatMessageType { text, system }

/// Local delivery status for optimistic chat rendering.
enum ChatMessageDelivery { sent, pending, failed }

/// A chat or system message in a group thread.
@freezed
abstract class ChatMessage with _$ChatMessage {
  /// Creates a [ChatMessage].
  const factory ChatMessage({
    required String id,
    required ChatMessageType type,
    required String body,
    required DateTime createdAt,
    String? clientMessageId,
    String? senderId,
    String? systemCode,
    @Default(<String, Object?>{}) Map<String, Object?> params,
    @Default(ChatMessageDelivery.sent) ChatMessageDelivery delivery,
  }) = _ChatMessage;
}

/// A cursor-paged slice of chat messages (newest first).
@freezed
abstract class ChatMessagePage with _$ChatMessagePage {
  /// Creates a [ChatMessagePage].
  const factory ChatMessagePage({
    required List<ChatMessage> items,
    String? nextBefore,
  }) = _ChatMessagePage;
}

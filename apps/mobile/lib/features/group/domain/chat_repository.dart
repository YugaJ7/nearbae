import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/group/domain/chat_message.dart';

/// Repository for group chat messages.
abstract interface class ChatRepository {
  /// Fetches paged chat messages for [groupId] (newest first).
  Future<Result<ChatMessagePage, AppFailure>> listMessages(
    String groupId, {
    String? before,
  });

  /// Sends a text message to [groupId] idempotently using [clientMessageId].
  Future<Result<ChatMessage, AppFailure>> sendMessage(
    String groupId, {
    required String clientMessageId,
    required String body,
  });
}

import 'package:nearbae/core/realtime/realtime_client.dart';
import 'package:nearbae/features/group/data/group_mapper.dart';
import 'package:nearbae/features/group/domain/chat_message.dart';

/// `message.created` events for [groupId] as domain [ChatMessage]s.
Stream<ChatMessage> groupChatMessages(
  RealtimeClient realtime,
  String groupId,
) => realtime.messageCreated
    .where((event) => event.data.message.groupId.value == groupId)
    .map((event) => event.data.message.toDomain());

import type { Message } from './message.schema';
import type { MessageDto } from './messages.dto';

/** Maps a `Message` Mongoose document to the OpenAPI `MessageDto` wire shape. */
export function toMessageDto(doc: Message): MessageDto {
  const isSystem = doc.type === 'system';
  return {
    id: doc._id.toHexString(),
    groupId: doc.groupId.toHexString(),
    senderId: doc.senderId !== null ? doc.senderId.toHexString() : null,
    clientMessageId: doc.clientMessageId ?? '',
    type: doc.type,
    body: isSystem ? null : doc.body,
    systemCode: isSystem ? doc.body : null,
    params: doc.params ?? null,
    createdAt: doc.createdAt.toISOString(),
  };
}

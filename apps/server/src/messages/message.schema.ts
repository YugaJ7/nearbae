import { Schema, type Types } from 'mongoose';

export const MESSAGE_MODEL = 'Message';
export const MESSAGE_TYPES = ['text', 'system'] as const;
export type MessageType = (typeof MESSAGE_TYPES)[number];
/** ADR 0034 #12: text only, 1–1000 characters. */
export const MESSAGE_MAX_LENGTH = 1000;

/** A `messages` document (data-model §2.7). Deleted with its group at close (ADR 0034 #1). */
export interface Message {
  readonly _id: Types.ObjectId;
  readonly groupId: Types.ObjectId;
  /** `null` for system messages. */
  readonly senderId: Types.ObjectId | null;
  /** Client-generated id for idempotent sends; `null` for system messages. */
  readonly clientMessageId: string | null;
  readonly type: MessageType;
  /** Text body, or the system message key (e.g. `group_created`). */
  readonly body: string;
  /** Parameters of a system message (first names, amounts); never coordinates. */
  readonly params: Readonly<Record<string, string>> | null;
  readonly createdAt: Date;
}

export const MessageSchema = new Schema<Message>(
  {
    groupId: { type: Schema.Types.ObjectId, required: true },
    senderId: { type: Schema.Types.ObjectId, default: null },
    clientMessageId: { type: String, default: null, maxlength: 64 },
    type: { type: String, enum: MESSAGE_TYPES, required: true },
    body: { type: String, required: true, maxlength: MESSAGE_MAX_LENGTH },
    params: { type: Schema.Types.Mixed, default: null },
  },
  { collection: 'messages', timestamps: { createdAt: true, updatedAt: false }, versionKey: false },
);

MessageSchema.index({ groupId: 1, _id: -1 });
MessageSchema.index(
  { groupId: 1, clientMessageId: 1 },
  { unique: true, partialFilterExpression: { clientMessageId: { $type: 'string' } } },
);

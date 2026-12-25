import { Schema, type Types } from 'mongoose';

import { PLATFORMS, type Platform } from '../app-config/app-config.dto';
import { MEMBER_ROLES, type MemberRole } from '../groups/group.schema';

export const ORDER_HISTORY_MODEL = 'OrderHistory';

/**
 * One row per active member of a group that closed `completed` (data-model §2.15, ADR 0020,
 * ADR 0034 #5). Kept until the account is deleted.
 */
export interface OrderHistory {
  readonly _id: Types.ObjectId;
  readonly userId: Types.ObjectId;
  /** Opaque hex of the deleted group's id; dedupe only. */
  readonly groupRef: string;
  readonly closedAt: Date;
  readonly platform: Platform;
  readonly origin: 'match' | 'run';
  readonly groupSize: number;
  readonly role: MemberRole;
  readonly cartValueInr: number;
  readonly shareInr: number;
  readonly feeSavedInr: number;
  /** First names of the other members active at close (ADR 0034 #5, human decision). */
  readonly coMembers: readonly string[];
  /** Who `coMembers` are, in the same order, so a deleted account can be found (ADR 0036). */
  readonly coMemberIds?: readonly Types.ObjectId[];
}

export const OrderHistorySchema = new Schema<OrderHistory>(
  {
    userId: { type: Schema.Types.ObjectId, required: true },
    groupRef: { type: String, required: true },
    closedAt: { type: Date, required: true },
    platform: { type: String, enum: PLATFORMS, required: true },
    origin: { type: String, enum: ['match', 'run'], required: true },
    groupSize: { type: Number, required: true, min: 2, max: 4 },
    role: { type: String, enum: MEMBER_ROLES, required: true },
    cartValueInr: { type: Number, required: true, min: 0 },
    shareInr: { type: Number, required: true, min: 0 },
    feeSavedInr: { type: Number, required: true, min: 0 },
    coMembers: { type: [String], default: [] },
    coMemberIds: { type: [Schema.Types.ObjectId], default: undefined },
  },
  { collection: 'orderHistory', versionKey: false },
);

OrderHistorySchema.index({ userId: 1, closedAt: -1 });
OrderHistorySchema.index({ userId: 1, groupRef: 1 }, { unique: true });
OrderHistorySchema.index({ groupRef: 1 });

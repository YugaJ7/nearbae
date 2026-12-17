import { Schema, type Types } from 'mongoose';

import { PLATFORMS, type Platform } from '../app-config/app-config.dto';

export const GROUP_MODEL = 'Group';

export const GROUP_STATUSES = ['open', 'host_needed', 'ordered', 'closed'] as const;
export type GroupStatus = (typeof GROUP_STATUSES)[number];
export const MEMBER_ROLES = ['host', 'joiner'] as const;
export type MemberRole = (typeof MEMBER_ROLES)[number];
export const MEMBER_STATES = ['active', 'left'] as const;
export type MemberState = (typeof MEMBER_STATES)[number];
export const PAYMENT_STATUSES = [
  'not_applicable',
  'pending',
  'sent',
  'confirmed',
  'cash_proposed',
  'cash_agreed',
] as const;
export type PaymentStatus = (typeof PAYMENT_STATUSES)[number];

/** SPEC §13: max 4 people per group. */
export const MAX_GROUP_MEMBERS = 4;

export interface GroupItem {
  readonly name: string;
  readonly amountInr: number;
}

export interface GroupMemberDoc {
  readonly userId: Types.ObjectId;
  readonly role: MemberRole;
  readonly state: MemberState;
  /** Shared inside the group (Phase 6); `null` until then (ADR 0032). */
  readonly item: GroupItem | null;
  readonly shareInr: number;
  readonly feeSavedInr: number;
  readonly payment: { readonly status: PaymentStatus };
  readonly itemUnavailable: boolean;
  readonly receivedAt: Date | null;
  readonly joinedAt: Date;
  readonly leftAt: Date | null;
}

/** A `groups` document (data-model §2.6, minimal Phase 5 subset; ADR 0032). */
export interface Group {
  readonly _id: Types.ObjectId;
  readonly origin: 'match' | 'run';
  readonly platform: Platform;
  readonly hostId: Types.ObjectId | null;
  readonly hostUpiId: string | null;
  readonly members: readonly GroupMemberDoc[];
  /** Denormalised count of `state: active` members, used for the atomic max-4 check. */
  readonly activeCount: number;
  readonly status: GroupStatus;
  readonly version: number;
  readonly freeDeliveryThresholdInr: number | null;
  readonly hostNeededSince: Date | null;
  readonly findMoreIntentId: Types.ObjectId | null;
  readonly createdAt: Date;
  readonly updatedAt: Date;
}

const GroupMemberSchema = new Schema<GroupMemberDoc>(
  {
    userId: { type: Schema.Types.ObjectId, required: true },
    role: { type: String, enum: MEMBER_ROLES, required: true },
    state: { type: String, enum: MEMBER_STATES, required: true, default: 'active' },
    item: {
      type: new Schema<GroupItem>(
        { name: { type: String, required: true }, amountInr: { type: Number, required: true } },
        { _id: false },
      ),
      default: null,
    },
    shareInr: { type: Number, required: true, min: 0 },
    feeSavedInr: { type: Number, required: true, min: 0 },
    payment: {
      status: { type: String, enum: PAYMENT_STATUSES, required: true },
    },
    itemUnavailable: { type: Boolean, default: false },
    receivedAt: { type: Date, default: null },
    joinedAt: { type: Date, required: true },
    leftAt: { type: Date, default: null },
  },
  { _id: false },
);

export const GroupSchema = new Schema<Group>(
  {
    origin: { type: String, enum: ['match', 'run'], required: true },
    platform: { type: String, enum: PLATFORMS, required: true },
    hostId: { type: Schema.Types.ObjectId, default: null },
    hostUpiId: { type: String, default: null },
    members: { type: [GroupMemberSchema], required: true },
    activeCount: { type: Number, required: true, min: 0, max: MAX_GROUP_MEMBERS },
    status: { type: String, enum: GROUP_STATUSES, required: true },
    version: { type: Number, required: true, default: 1 },
    freeDeliveryThresholdInr: { type: Number, default: null },
    hostNeededSince: { type: Date, default: null },
    findMoreIntentId: { type: Schema.Types.ObjectId, default: null },
  },
  { collection: 'groups', timestamps: true, versionKey: false },
);

GroupSchema.index({ 'members.userId': 1, status: 1 });

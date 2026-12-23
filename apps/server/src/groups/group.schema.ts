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

export const GROUP_CLOSE_REASONS = [
  'completed',
  'host_left',
  'not_enough_members',
  'admin_closed',
] as const;
export type GroupCloseReason = (typeof GROUP_CLOSE_REASONS)[number];
export const PAYMENT_METHODS = ['upi', 'cash'] as const;
export type PaymentMethod = (typeof PAYMENT_METHODS)[number];

/** ADR 0034 #2: any number of items per member, capped against abuse. */
export const MAX_ITEMS_PER_MEMBER = 50;
export const MAX_ITEM_QUANTITY = 99;
export const MAX_SHARE_INR = 20_000;

/** One line of a member's list (ADR 0034 #2): `amountInr` is the optional line total. */
export interface GroupItem {
  readonly name: string;
  readonly quantity: number;
  readonly amountInr: number | null;
}

export interface MemberPayment {
  readonly status: PaymentStatus;
  readonly method: PaymentMethod | null;
  readonly sentAt: Date | null;
  readonly confirmedAt: Date | null;
  /** Host reminder throttle (ADR 0034 #8); not part of the snapshot, no version bump. */
  readonly lastRemindedAt: Date | null;
}

export interface MeetingPoint {
  readonly label: string;
  readonly note: string | null;
  readonly setBy: Types.ObjectId;
  readonly setAt: Date;
}

export interface GroupMemberDoc {
  readonly userId: Types.ObjectId;
  readonly role: MemberRole;
  readonly state: MemberState;
  /** Entered inside the group (ADR 0034 #2); empty at join. */
  readonly items: readonly GroupItem[];
  /** What this joiner pays the host: the sum of item amounts unless overridden (ADR 0034 #3). */
  readonly shareInr: number;
  /** Join snapshot of the member's intent (ADR 0034 #5, #9). */
  readonly cartValueInr: number;
  readonly gapInr: number;
  readonly feeSavedInr: number;
  readonly payment: MemberPayment;
  readonly itemUnavailable: boolean;
  readonly receivedAt: Date | null;
  readonly joinedAt: Date;
  readonly leftAt: Date | null;
}

/** A `groups` document (data-model §2.6; ADR 0032, 0034). Deleted at close (ADR 0034 #1). */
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
  /** Set whenever the group is `host_needed`, including at creation (ADR 0034 #10). */
  readonly hostNeededSince: Date | null;
  /** When the +5 min "pick a host" push went out for the current `hostNeededSince`. */
  readonly hostNudgeSentAt: Date | null;
  readonly meetingPoint: MeetingPoint | null;
  readonly orderPlacedAt: Date | null;
  readonly remindersSent: number;
  readonly closeReason: GroupCloseReason | null;
  readonly createdAt: Date;
  readonly updatedAt: Date;
}

const GroupMemberSchema = new Schema<GroupMemberDoc>(
  {
    userId: { type: Schema.Types.ObjectId, required: true },
    role: { type: String, enum: MEMBER_ROLES, required: true },
    state: { type: String, enum: MEMBER_STATES, required: true, default: 'active' },
    items: {
      type: [
        new Schema<GroupItem>(
          {
            name: { type: String, required: true, maxlength: 60 },
            quantity: { type: Number, required: true, min: 1, max: MAX_ITEM_QUANTITY },
            amountInr: { type: Number, default: null, min: 0, max: MAX_SHARE_INR },
          },
          { _id: false },
        ),
      ],
      default: [],
    },
    shareInr: { type: Number, required: true, min: 0, max: MAX_SHARE_INR },
    cartValueInr: { type: Number, required: true, min: 0 },
    gapInr: { type: Number, required: true, min: 0 },
    feeSavedInr: { type: Number, required: true, min: 0 },
    payment: {
      status: { type: String, enum: PAYMENT_STATUSES, required: true },
      method: { type: String, enum: [...PAYMENT_METHODS, null], default: null },
      sentAt: { type: Date, default: null },
      confirmedAt: { type: Date, default: null },
      lastRemindedAt: { type: Date, default: null },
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
    hostNudgeSentAt: { type: Date, default: null },
    meetingPoint: {
      type: new Schema<MeetingPoint>(
        {
          label: { type: String, required: true, maxlength: 60 },
          note: { type: String, default: null, maxlength: 120 },
          setBy: { type: Schema.Types.ObjectId, required: true },
          setAt: { type: Date, required: true },
        },
        { _id: false },
      ),
      default: null,
    },
    orderPlacedAt: { type: Date, default: null },
    remindersSent: { type: Number, default: 0, min: 0, max: 3 },
    closeReason: { type: String, enum: [...GROUP_CLOSE_REASONS, null], default: null },
  },
  { collection: 'groups', timestamps: true, versionKey: false },
);

GroupSchema.index({ 'members.userId': 1, status: 1 });
// Timer sweepers (ADR 0034 #13): hostless groups and ordered groups awaiting reminders.
GroupSchema.index({ status: 1, hostNeededSince: 1 });
GroupSchema.index({ status: 1, orderPlacedAt: 1 });

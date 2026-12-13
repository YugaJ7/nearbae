import { Schema, type Types } from 'mongoose';

export const MEMBERSHIP_MODEL = 'Membership';

export const MEMBERSHIP_ROLES = ['member', 'admin'] as const;
export type MembershipRole = (typeof MEMBERSHIP_ROLES)[number];

export const VERIFIED_BY_VALUES = ['code', 'email', 'admin'] as const;
export type VerifiedBy = (typeof VERIFIED_BY_VALUES)[number];

/** A `memberships` document as stored (docs/data-model.md §2.3). Read with `.lean()`. */
export interface Membership {
  readonly _id: Types.ObjectId;
  readonly userId: Types.ObjectId;
  readonly circleId: Types.ObjectId;
  readonly role: MembershipRole;
  readonly verifiedBy: VerifiedBy;
  readonly createdAt: Date;
  readonly updatedAt: Date;
}

export const MembershipSchema = new Schema<Membership>(
  {
    userId: { type: Schema.Types.ObjectId, ref: 'User', required: true },
    circleId: { type: Schema.Types.ObjectId, ref: 'Circle', required: true },
    role: { type: String, enum: MEMBERSHIP_ROLES, required: true, default: 'member' },
    verifiedBy: { type: String, enum: VERIFIED_BY_VALUES, required: true },
  },
  { collection: 'memberships', timestamps: true, strict: 'throw' },
);

// Indexes (docs/data-model.md §2.3).
MembershipSchema.index({ userId: 1, circleId: 1 }, { unique: true });
MembershipSchema.index({ circleId: 1 });

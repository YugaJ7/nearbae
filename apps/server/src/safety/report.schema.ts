import { type QueryFilter, Schema, type Types } from 'mongoose';

import { MESSAGE_MAX_LENGTH } from '../messages/message.schema';
import { ADMIN_NOTE_MAX_LENGTH, REPORT_DETAILS_MAX_LENGTH } from './safety.constants';

export const REPORT_MODEL = 'Report';

export const REPORT_REASONS = [
  'harassment',
  'unsafe_behaviour',
  'no_show',
  'payment_issue',
  'fake_profile',
  'underage',
  'spam',
  'other',
] as const;
export type ReportReason = (typeof REPORT_REASONS)[number];

export const REPORT_STATUSES = ['open', 'actioned', 'dismissed'] as const;
export type ReportStatus = (typeof REPORT_STATUSES)[number];

export const REPORT_ACTIONS = ['none', 'warned', 'suspended', 'deleted'] as const;
export type ReportAction = (typeof REPORT_ACTIONS)[number];
/** The decisions that keep a person from coming back after deleting the account (ADR 0037 #1). */
export const UPHELD_ACTIONS: readonly ReportAction[] = ['suspended', 'deleted'];

export interface EvidenceMessage {
  readonly senderId: Types.ObjectId;
  readonly body: string;
  readonly createdAt: Date;
}

export interface ReportResolution {
  readonly action: ReportAction;
  readonly note?: string;
  readonly adminId: Types.ObjectId;
  readonly resolvedAt: Date;
}

/** A `reports` row (docs/data-model.md §2.11). */
export interface Report {
  readonly _id: Types.ObjectId;
  readonly reporterId: Types.ObjectId;
  readonly targetUserId: Types.ObjectId;
  readonly groupId?: Types.ObjectId;
  readonly reason: ReportReason;
  readonly details?: string;
  /** Copied from the group chat when the report is filed: the chat is deleted when the group closes. */
  readonly evidence?: { readonly messages: readonly EvidenceMessage[] };
  /** The two people shared a group or a request in the last 30 days, so it counts for auto-hide. */
  readonly qualifies: boolean;
  readonly status: ReportStatus;
  readonly resolution?: ReportResolution;
  readonly createdAt: Date;
  /** Set when the report is resolved: a year after it was filed. The sweeper drops open ones. */
  readonly expiresAt?: Date;
}

/** The reports that count towards hiding this person from nearby. */
export function openQualifying(targetUserId: Types.ObjectId): QueryFilter<Report> {
  return { targetUserId, status: 'open', qualifies: true };
}

export const ReportSchema = new Schema<Report>(
  {
    reporterId: { type: Schema.Types.ObjectId, required: true },
    targetUserId: { type: Schema.Types.ObjectId, required: true },
    groupId: { type: Schema.Types.ObjectId },
    reason: { type: String, enum: REPORT_REASONS, required: true },
    details: { type: String, maxlength: REPORT_DETAILS_MAX_LENGTH },
    evidence: {
      type: new Schema(
        {
          messages: [
            new Schema(
              {
                senderId: { type: Schema.Types.ObjectId, required: true },
                body: { type: String, required: true, maxlength: MESSAGE_MAX_LENGTH },
                createdAt: { type: Date, required: true },
              },
              { _id: false },
            ),
          ],
        },
        { _id: false },
      ),
      required: false,
    },
    qualifies: { type: Boolean, required: true },
    status: { type: String, enum: REPORT_STATUSES, required: true, default: 'open' },
    resolution: {
      type: new Schema(
        {
          action: { type: String, enum: REPORT_ACTIONS, required: true },
          note: { type: String, maxlength: ADMIN_NOTE_MAX_LENGTH },
          adminId: { type: Schema.Types.ObjectId, required: true },
          resolvedAt: { type: Date, required: true },
        },
        { _id: false },
      ),
      required: false,
    },
    expiresAt: { type: Date },
  },
  {
    collection: 'reports',
    timestamps: { createdAt: true, updatedAt: false },
    versionKey: false,
    strict: 'throw',
  },
);

ReportSchema.index({ status: 1, createdAt: -1 });
ReportSchema.index({ targetUserId: 1, status: 1 });
// One open report per pair, so three open reports always come from three different people.
ReportSchema.index(
  { reporterId: 1, targetUserId: 1 },
  { unique: true, partialFilterExpression: { status: 'open' } },
);
ReportSchema.index({ expiresAt: 1 }, { expireAfterSeconds: 0 });

import { Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { type Model, type Types, mongo } from 'mongoose';

import type { Platform } from '../app-config/app-config.dto';
import {
  INTENT_MODEL,
  type Intent,
  type IntentMode,
  type IntentPoint,
  type RadiusM,
} from './intent.schema';

export interface NewIntentData {
  readonly userId: Types.ObjectId;
  readonly mode: IntentMode;
  readonly platform: Platform;
  readonly itemName: string;
  readonly amountInr: number;
  readonly cartValueInr?: number;
  readonly freeDeliveryThresholdInr?: number;
  readonly deliveryFeeInr?: number;
  readonly radiusM: RadiusM;
  readonly location: IntentPoint;
  readonly landmark?: string;
  readonly expiresAt: Date;
}

export interface IntentUpdateFields {
  readonly platform?: Platform;
  readonly itemName?: string;
  readonly amountInr?: number;
  readonly cartValueInr?: number;
  readonly freeDeliveryThresholdInr?: number | null;
  readonly deliveryFeeInr?: number | null;
  readonly radiusM?: RadiusM;
  readonly location?: IntentPoint;
  readonly landmark?: string | null;
}

export type CreateIntentResult =
  { readonly kind: 'created'; readonly intent: Intent } | { readonly kind: 'already_active' };

const DUPLICATE_KEY = 11000;

function isDuplicateKeyError(error: unknown): error is mongo.MongoServerError {
  return error instanceof mongo.MongoServerError && error.code === DUPLICATE_KEY;
}

/** Data access for `intents`. Returns plain (lean) documents. */
@Injectable()
export class IntentsRepository {
  constructor(@InjectModel(INTENT_MODEL) private readonly intents: Model<Intent>) {}

  async findById(id: Types.ObjectId): Promise<Intent | null> {
    return this.intents.findById(id).lean<Intent>().exec();
  }

  async findActiveByUserId(userId: Types.ObjectId, now: Date): Promise<Intent | null> {
    return this.intents
      .findOne({ userId, status: 'active', expiresAt: { $gt: now } })
      .lean<Intent>()
      .exec();
  }

  /**
   * Closes the user's active intents whose expiry already passed (the sweeper may not have run
   * yet), so the one-active-intent index never blocks a new post. Returns the closed intents with their pre-expiry location so the caller can fan out
   * `removed`; the stored documents have the location unset.
   */
  async expireStale(userId: Types.ObjectId, now: Date): Promise<Intent[]> {
    const stale = await this.intents
      .find({ userId, status: 'active', expiresAt: { $lte: now } })
      .lean<Intent[]>()
      .exec();
    const closed: Intent[] = [];
    for (const intent of stale) {
      const result = await this.intents
        .updateOne(
          { _id: intent._id, status: 'active', expiresAt: { $lte: now } },
          { $set: { status: 'expired', expiresAt: now }, $unset: { location: 1 } },
        )
        .exec();
      if (result.modifiedCount === 1) closed.push({ ...intent, status: 'expired', expiresAt: now });
    }
    return closed;
  }

  async create(data: NewIntentData): Promise<CreateIntentResult> {
    try {
      const created = await this.intents.create({
        userId: data.userId,
        mode: data.mode,
        platform: data.platform,
        itemName: data.itemName,
        amountInr: data.amountInr,
        cartValueInr: data.cartValueInr ?? null,
        freeDeliveryThresholdInr: data.freeDeliveryThresholdInr ?? null,
        deliveryFeeInr: data.deliveryFeeInr ?? null,
        radiusM: data.radiusM,
        location: data.location,
        landmark: data.landmark ?? null,
        status: 'active',
        renewCount: 0,
        expiresAt: data.expiresAt,
      });
      return { kind: 'created', intent: created.toObject() };
    } catch (error) {
      if (isDuplicateKeyError(error)) {
        return { kind: 'already_active' };
      }
      throw error;
    }
  }

  async updateActive(
    id: Types.ObjectId,
    userId: Types.ObjectId,
    now: Date,
    fields: IntentUpdateFields,
  ): Promise<Intent | null> {
    return this.intents
      .findOneAndUpdate(
        { _id: id, userId, status: 'active', expiresAt: { $gt: now } },
        { $set: fields },
        { returnDocument: 'after', runValidators: true },
      )
      .lean<Intent>()
      .exec();
  }

  async renewActive(
    id: Types.ObjectId,
    userId: Types.ObjectId,
    now: Date,
    newExpiresAt: Date,
  ): Promise<Intent | null> {
    return this.intents
      .findOneAndUpdate(
        { _id: id, userId, status: 'active', expiresAt: { $gt: now } },
        { $set: { expiresAt: newExpiresAt }, $inc: { renewCount: 1 } },
        { returnDocument: 'after' },
      )
      .lean<Intent>()
      .exec();
  }

  async stopActive(id: Types.ObjectId, userId: Types.ObjectId, now: Date): Promise<Intent | null> {
    return this.intents
      .findOneAndUpdate(
        { _id: id, userId, status: 'active', expiresAt: { $gt: now } },
        { $set: { status: 'cancelled', expiresAt: now }, $unset: { location: 1 } },
        { returnDocument: 'after' },
      )
      .lean<Intent>()
      .exec();
  }
}

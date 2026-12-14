import { Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { type Model, type Types, mongo } from 'mongoose';

import { USER_MODEL, type User, type UserAvatar, type UserSettings } from './user.schema';

/** What a first session stores; everything else comes from schema defaults. */
export interface NewUser {
  readonly firebaseUid: string;
  readonly email: string;
  readonly emailDomain: string;
  readonly emailVerified: boolean;
  readonly avatar: UserAvatar;
}

export type ProvisionResult =
  | { readonly kind: 'existing'; readonly user: User }
  | { readonly kind: 'created'; readonly user: User }
  /** Another live account (different uid) already holds this email. */
  | { readonly kind: 'email_taken' };

/** Fields that `PATCH /v1/me` can set on an active user document. */
export type ProfileSet = Partial<Pick<User, 'name' | 'gender' | 'avatar' | 'upiId'>> & {
  'settings.womenOnlyRadar'?: false;
};

/** Fields that `PATCH /v1/me` can unset on an active user document. */
export type ProfileUnsetKey = 'upiId';

const DUPLICATE_KEY = 11000;

/** Data access for `users`. Returns plain (lean) documents; no business rules live here. */
@Injectable()
export class UsersRepository {
  constructor(@InjectModel(USER_MODEL) private readonly users: Model<User>) {}

  async findByFirebaseUid(firebaseUid: string): Promise<User | null> {
    return this.users.findOne({ firebaseUid }).lean<User>().exec();
  }

  async findById(id: string): Promise<User | null> {
    return this.users.findById(id).lean<User>().exec();
  }

  /**
   * Atomically returns the user with this uid, creating it if absent. Concurrent first sessions for
   * one uid race on the unique `firebaseUid` index; the loser re-reads the winner's document.
   */
  async provision(newUser: NewUser): Promise<ProvisionResult> {
    try {
      const result = await this.users
        .findOneAndUpdate(
          { firebaseUid: newUser.firebaseUid },
          { $setOnInsert: newUser },
          {
            upsert: true,
            returnDocument: 'after',
            includeResultMetadata: true,
            runValidators: true,
            lean: true,
          },
        )
        .exec();
      const user = result.value as User | null;
      if (user === null) {
        throw new Error('Upsert returned no document');
      }
      return result.lastErrorObject?.updatedExisting === true
        ? { kind: 'existing', user }
        : { kind: 'created', user };
    } catch (error: unknown) {
      if (!isDuplicateKeyError(error)) {
        throw error;
      }
      if ('email' in (error.keyPattern ?? {})) {
        return { kind: 'email_taken' };
      }
      const winner = await this.findByFirebaseUid(newUser.firebaseUid);
      if (winner === null) {
        throw error;
      }
      return { kind: 'existing', user: winner };
    }
  }

  /**
   * Records the user's acceptance of the current terms and privacy versions plus 18+ confirmation.
   * Returns the updated user, or `null` if no active user matched.
   */
  async recordLegalAcceptance(
    userId: Types.ObjectId,
    legal: NonNullable<User['legal']>,
  ): Promise<User | null> {
    return this.users
      .findOneAndUpdate(
        { _id: userId, status: 'active' },
        { $set: { legal } },
        { returnDocument: 'after', runValidators: true, lean: true },
      )
      .exec();
  }

  /**
   * Updates mutable profile fields on an active user and optionally unsets cleared fields.
   * Returns the updated user, or `null` if no active user matched.
   */
  async updateProfile(
    userId: Types.ObjectId,
    set: ProfileSet,
    unset: readonly ProfileUnsetKey[],
  ): Promise<User | null> {
    const update: {
      $set?: ProfileSet;
      $unset?: Partial<Record<ProfileUnsetKey, 1>>;
    } = {};
    if (Object.keys(set).length > 0) {
      update.$set = set;
    }
    if (unset.length > 0) {
      const unsetDoc: Partial<Record<ProfileUnsetKey, 1>> = {};
      for (const key of unset) {
        unsetDoc[key] = 1;
      }
      update.$unset = unsetDoc;
    }
    return this.users
      .findOneAndUpdate({ _id: userId, status: 'active' }, update, {
        returnDocument: 'after',
        runValidators: true,
        lean: true,
      })
      .exec();
  }

  /**
   * Replaces `settings` on an active user document.
   * Returns the updated user, or `null` if no active user matched.
   */
  /** `womenOnlyRadar: true` only matches a `female` user, so a concurrent gender change cannot slip past. */
  async replaceSettings(userId: Types.ObjectId, settings: UserSettings): Promise<User | null> {
    return this.users
      .findOneAndUpdate(
        {
          _id: userId,
          status: 'active',
          ...(settings.womenOnlyRadar ? { gender: 'female' } : {}),
        },
        { $set: { settings } },
        { returnDocument: 'after', runValidators: true, lean: true },
      )
      .exec();
  }
}

function isDuplicateKeyError(error: unknown): error is mongo.MongoServerError {
  return error instanceof mongo.MongoServerError && error.code === DUPLICATE_KEY;
}

import { Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import type { Model, Types } from 'mongoose';

import { DEVICE_MODEL, type Device } from './device.schema';
import type { RegisterDeviceRequestDto } from './devices.dto';

const DUPLICATE_KEY = 11000;

/** Data access for `devices` (FCM registration tokens). */
@Injectable()
export class DevicesRepository {
  constructor(@InjectModel(DEVICE_MODEL) private readonly devices: Model<Device>) {}

  /**
   * Upserts a device by its FCM token. If the token previously belonged to another user (e.g.
   * shared device after sign-out), it is reassigned to `userId`.
   */
  async upsert(
    userId: Types.ObjectId,
    dto: RegisterDeviceRequestDto,
    now: Date = new Date(),
  ): Promise<void> {
    const write = () =>
      this.devices
        .findOneAndUpdate(
          { token: dto.token },
          {
            $set: {
              userId,
              platform: dto.platform,
              appVersion: dto.appVersion,
              lastSeenAt: now,
            },
          },
          { upsert: true, returnDocument: 'after', runValidators: true, lean: true },
        )
        .exec();
    try {
      await write();
    } catch (error: unknown) {
      // Two first-time registrations of one token race on the unique index; the loser updates.
      if ((error as { code?: unknown }).code !== DUPLICATE_KEY) throw error;
      await write();
    }
  }

  /** Removes a token only if it belongs to `userId`. Returns true when a row was deleted. */
  async remove(userId: Types.ObjectId, token: string): Promise<boolean> {
    const result = await this.devices.deleteOne({ userId, token }).exec();
    return result.deletedCount > 0;
  }

  /** Deletes all but the `keep` most recently seen devices of `userId`. Returns rows deleted. */
  async keepNewest(userId: Types.ObjectId, keep: number): Promise<number> {
    const extra = await this.devices
      .find({ userId }, { _id: 1 })
      .sort({ lastSeenAt: -1 })
      .skip(keep)
      .lean<Pick<Device, '_id'>[]>()
      .exec();
    if (extra.length === 0) return 0;
    const result = await this.devices
      .deleteMany({ _id: { $in: extra.map((row) => row._id) } })
      .exec();
    return result.deletedCount;
  }

  /** Returns all FCM tokens currently registered for `userId`. */
  async tokensFor(userId: Types.ObjectId): Promise<string[]> {
    const docs = await this.devices
      .find({ userId }, { token: 1, _id: 0 })
      .lean<Pick<Device, 'token'>[]>()
      .exec();
    return docs.map((doc) => doc.token);
  }

  /** Bulk-deletes invalid/unregistered FCM tokens. Returns the number of rows deleted. */
  async removeTokens(tokens: readonly string[]): Promise<number> {
    if (tokens.length === 0) {
      return 0;
    }
    const result = await this.devices.deleteMany({ token: { $in: [...tokens] } }).exec();
    return result.deletedCount;
  }
}

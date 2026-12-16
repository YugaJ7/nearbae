import {
  Inject,
  Injectable,
  Logger,
  type OnModuleDestroy,
  type OnModuleInit,
} from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { type Model, mongo } from 'mongoose';

import { INTENT_EVENTS, type IntentEventsPort } from '../intent-events.port';
import { INTENT_MODEL, type Intent } from '../intent.schema';
import { INTENT_EXPIRY_NOTICE_MODEL, type IntentExpiryNotice } from './intent-expiry-notice.schema';

export const SWEEP_INTERVAL_MS = 15_000;
export const EXPIRY_NOTICE_WINDOW_MS = 5 * 60 * 1000;
const MS_PER_MINUTE = 60_000;
const DUPLICATE_KEY_ERROR_CODE = 11000;

function isDuplicateKeyError(error: unknown): boolean {
  if (error instanceof mongo.MongoServerError) {
    return error.code === DUPLICATE_KEY_ERROR_CODE;
  }
  return (
    typeof error === 'object' &&
    error !== null &&
    'code' in error &&
    error.code === DUPLICATE_KEY_ERROR_CODE
  );
}

export interface SweepResult {
  readonly expired: number;
  readonly noticed: number;
}

/**
 * In-process sweeper that transitions expired `active` intents to `expired` (stripping location)
 * and emits a single "expiring soon" notice 5 minutes before `expiresAt`.
 */
@Injectable()
export class IntentExpirySweeper implements OnModuleInit, OnModuleDestroy {
  private readonly logger = new Logger(IntentExpirySweeper.name);
  private timer: NodeJS.Timeout | null = null;
  private running = false;

  constructor(
    @InjectModel(INTENT_MODEL) private readonly intents: Model<Intent>,
    @InjectModel(INTENT_EXPIRY_NOTICE_MODEL)
    private readonly notices: Model<IntentExpiryNotice>,
    @Inject(INTENT_EVENTS) private readonly events: IntentEventsPort,
  ) {}

  onModuleInit(): void {
    this.timer = setInterval(() => {
      void this.tick();
    }, SWEEP_INTERVAL_MS);
    this.timer.unref();
  }

  onModuleDestroy(): void {
    if (this.timer !== null) {
      clearInterval(this.timer);
      this.timer = null;
    }
  }

  async tick(): Promise<void> {
    if (this.running) {
      return;
    }
    this.running = true;
    try {
      const result = await this.sweepOnce(new Date());
      if (result.expired > 0 || result.noticed > 0) {
        this.logger.log(
          { expired: result.expired, noticed: result.noticed },
          'Intent expiry sweep completed',
        );
      }
    } catch (error: unknown) {
      const errorName = error instanceof Error ? error.name : 'UnknownError';
      const errorMessage = error instanceof Error ? error.message : String(error);
      this.logger.error({ errorName, errorMessage }, 'Intent expiry sweep failed');
    } finally {
      this.running = false;
    }
  }

  async sweepOnce(now: Date): Promise<SweepResult> {
    const expired = await this.expireDueIntents(now);
    const noticed = await this.sendExpiryNotices(now);
    return { expired, noticed };
  }

  private async expireDueIntents(now: Date): Promise<number> {
    const due = await this.intents
      .find({ status: 'active', expiresAt: { $lte: now } }, { _id: 1 })
      .lean<Pick<Intent, '_id'>[]>()
      .exec();

    let expiredCount = 0;
    for (const candidate of due) {
      const snapshot = await this.intents
        .findOneAndUpdate(
          // expiresAt guard: a renew that lands between find and update must win.
          { _id: candidate._id, status: 'active', expiresAt: { $lte: now } },
          { $set: { status: 'expired', expiresAt: now }, $unset: { location: 1 } },
          { returnDocument: 'before' },
        )
        .lean<Intent>()
        .exec();

      if (snapshot !== null) {
        expiredCount += 1;
        await this.notifySafely(snapshot._id, () => this.events.onIntentExpired(snapshot));
      }
    }
    return expiredCount;
  }

  private async sendExpiryNotices(now: Date): Promise<number> {
    const windowEnd = new Date(now.getTime() + EXPIRY_NOTICE_WINDOW_MS);
    const expiring = await this.intents
      .find({ status: 'active', expiresAt: { $gt: now, $lte: windowEnd } })
      .lean<Intent[]>()
      .exec();

    let noticedCount = 0;
    for (const intent of expiring) {
      const key = `${intent._id.toString()}:${intent.expiresAt.toISOString()}`;
      try {
        await this.notices.collection.insertOne({
          key,
          intentId: intent._id,
          createdAt: now,
        });
      } catch (error: unknown) {
        if (isDuplicateKeyError(error)) {
          continue;
        }
        throw error;
      }

      const minutesLeft = Math.max(
        1,
        Math.ceil((intent.expiresAt.getTime() - now.getTime()) / MS_PER_MINUTE),
      );
      noticedCount += 1;
      await this.notifySafely(intent._id, () => this.events.onIntentExpiring(intent, minutesLeft));
    }
    return noticedCount;
  }

  /** One failing fan-out must not abort the rest of the sweep (code review). */
  private async notifySafely(
    intentId: Intent['_id'],
    send: () => void | Promise<void>,
  ): Promise<void> {
    try {
      await send();
    } catch (error: unknown) {
      this.logger.warn(
        {
          intentId: intentId.toString(),
          error: error instanceof Error ? error.message : 'unknown',
        },
        'Intent expiry fan-out failed',
      );
    }
  }
}

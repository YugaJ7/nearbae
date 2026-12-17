import { randomUUID } from 'node:crypto';
import { Inject, Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import type { Model } from 'mongoose';

import { PLATFORMS, type Platform } from '../app-config/app-config.dto';
import { INTENT_EVENTS, type IntentEventsPort } from '../intents/intent-events.port';
import {
  INTENT_LIFETIME_MS,
  INTENT_MODEL,
  INTENT_MODES,
  RADIUS_STEPS_M,
  toIntentPoint,
  type Intent,
} from '../intents/intent.schema';
import { defaultAvatarColor } from '../users/user.constants';
import { USER_MODEL, type User } from '../users/user.schema';
import type { DevSeedRequestDto, DevSeedResponseDto } from './dev-seed.dto';
import { SeedAutoResponder } from './seed-auto-responder';
import { randomSeedPoint } from './seed-geometry';

const SEED_NAMES = [
  'Aarav',
  'Diya',
  'Kabir',
  'Meera',
  'Rohan',
  'Ananya',
  'Vivaan',
  'Sanya',
  'Arjun',
  'Nisha',
] as const;

const SEED_ITEMS = [
  'Amul milk 500 ml',
  'Brown bread',
  'Cold coffee',
  'Maggi pack',
  'Banana 6 pcs',
  'Curd 400 g',
  'Eggs 6 pcs',
  'Potato chips',
] as const;

const SEED_EMAIL_DOMAIN = 'seed.nearbae.invalid';
const SEED_AMOUNT_MIN_INR = 20;
const SEED_AMOUNT_MAX_INR = 300;
const DEFAULT_LEGAL_VERSION = '1.0';

function pickRandom<T>(items: readonly T[], rng: () => number): T {
  const index = Math.floor(rng() * items.length);
  const item = items[index] ?? items[0];
  if (item === undefined) {
    throw new Error('Cannot pick from an empty array');
  }
  return item;
}

function randomInt(min: number, max: number, rng: () => number): number {
  return min + Math.floor(rng() * (max - min + 1));
}

/** Creates and clears development-only seed users and intents (`isSeed: true`). */
@Injectable()
export class DevSeedService {
  constructor(
    @InjectModel(USER_MODEL) private readonly users: Model<User>,
    @InjectModel(INTENT_MODEL) private readonly intents: Model<Intent>,
    @Inject(INTENT_EVENTS) private readonly intentEvents: IntentEventsPort,
    private readonly autoResponder: SeedAutoResponder,
  ) {}

  async seed(dto: DevSeedRequestDto, rng: () => number = Math.random): Promise<DevSeedResponseDto> {
    const userIds: string[] = [];
    const intentIds: string[] = [];
    const platforms = dto.platforms?.length ? dto.platforms : PLATFORMS;

    for (let i = 0; i < dto.count; i++) {
      const now = new Date();
      const user = await this.createSeedUser(now, rng);
      const intent = await this.createSeedIntent(user, dto, platforms, now, rng);
      await this.intentEvents.onIntentCreated(intent);
      userIds.push(user._id.toString());
      intentIds.push(intent._id.toString());
    }

    this.autoResponder.configure(userIds, dto.autoRespond);
    return { userIds, intentIds };
  }

  async clear(): Promise<void> {
    await this.intents.deleteMany({ isSeed: true }).exec();
    await this.users.deleteMany({ isSeed: true }).exec();
    this.autoResponder.reset();
  }

  private async createSeedUser(now: Date, rng: () => number): Promise<User> {
    const id = randomUUID();
    const firebaseUid = `seed-${id}`;
    const created = await this.users.create({
      firebaseUid,
      email: `${id}@${SEED_EMAIL_DOMAIN}`,
      emailDomain: SEED_EMAIL_DOMAIN,
      emailVerified: true,
      name: pickRandom(SEED_NAMES, rng),
      avatar: { type: 'initial', value: defaultAvatarColor(firebaseUid) },
      stats: { ratingUp: 0, ratingDown: 0, ordersPooled: 0, feesSavedInr: 0 },
      legal: {
        termsVersion: DEFAULT_LEGAL_VERSION,
        privacyVersion: DEFAULT_LEGAL_VERSION,
        acceptedAt: now,
        ageConfirmedAt: now,
      },
      status: 'active',
      isSeed: true,
    });
    return created.toObject();
  }

  private async createSeedIntent(
    user: User,
    dto: DevSeedRequestDto,
    platforms: readonly Platform[],
    now: Date,
    rng: () => number,
  ): Promise<Intent> {
    const position = randomSeedPoint(dto.lat, dto.lng, rng);
    const created = await this.intents.create({
      userId: user._id,
      mode: pickRandom(INTENT_MODES, rng),
      platform: pickRandom(platforms, rng),
      itemName: pickRandom(SEED_ITEMS, rng),
      amountInr: randomInt(SEED_AMOUNT_MIN_INR, SEED_AMOUNT_MAX_INR, rng),
      radiusM: dto.radiusM ?? pickRandom(RADIUS_STEPS_M, rng),
      location: toIntentPoint(position),
      status: 'active',
      renewCount: 0,
      expiresAt: new Date(now.getTime() + INTENT_LIFETIME_MS),
      isSeed: true,
    });
    return created.toObject();
  }
}

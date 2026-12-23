import { randomUUID } from 'node:crypto';
import { Inject, Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { type Model, Types } from 'mongoose';

import { PLATFORMS, type Platform } from '../app-config/app-config.dto';
import { GROUP_MODEL, type Group } from '../groups/group.schema';
import { INTENT_EVENTS, type IntentEventsPort } from '../intents/intent-events.port';
import {
  INTENT_LIFETIME_MS,
  INTENT_MODEL,
  RADIUS_STEPS_M,
  thresholdOf,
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

const SEED_EMAIL_DOMAIN = 'seed.nearbae.invalid';
const SEED_CART_MIN_INR = 20;
const SEED_CART_MAX_INR = 300;
/** Common free-delivery thresholds in the delivery apps. */
const SEED_THRESHOLDS_INR = [99, 149, 199, 249] as const;
/** One hostless seed group per this many seeds (ADR 0033 #4); groups have 2–3 members. */
const SEEDS_PER_GROUP = 5;
const SEED_GROUP_MIN = 2;
const SEED_GROUP_MAX = 3;
const SEED_FEE_SAVED_INR = 30;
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

/** Sizes of the hostless seed groups: one per {@link SEEDS_PER_GROUP} seeds, 2–3 members each. */
export function planSeedGroups(count: number, rng: () => number): number[] {
  const sizes: number[] = [];
  let left = count;
  for (let g = Math.floor(count / SEEDS_PER_GROUP); g > 0 && left >= SEED_GROUP_MIN; g--) {
    const size = Math.min(randomInt(SEED_GROUP_MIN, SEED_GROUP_MAX, rng), left);
    sizes.push(size);
    left -= size;
  }
  return sizes;
}

/** Creates and clears development-only seed users and intents (`isSeed: true`). */
@Injectable()
export class DevSeedService {
  constructor(
    @InjectModel(USER_MODEL) private readonly users: Model<User>,
    @InjectModel(INTENT_MODEL) private readonly intents: Model<Intent>,
    @InjectModel(GROUP_MODEL) private readonly groups: Model<Group>,
    @Inject(INTENT_EVENTS) private readonly intentEvents: IntentEventsPort,
    private readonly autoResponder: SeedAutoResponder,
  ) {}

  async seed(dto: DevSeedRequestDto, rng: () => number = Math.random): Promise<DevSeedResponseDto> {
    const platforms = dto.platforms?.length ? dto.platforms : PLATFORMS;
    const seeded: { user: User; intent: Intent }[] = [];
    const seedOne = async (platform: Platform): Promise<{ user: User; intent: Intent }> => {
      const now = new Date();
      const user = await this.createSeedUser(now, rng);
      const entry = { user, intent: await this.createSeedIntent(user, dto, platform, now, rng) };
      seeded.push(entry);
      return entry;
    };

    // Hostless groups first (members of one group share a platform), then single seeds.
    for (const size of planSeedGroups(dto.count, rng)) {
      const platform = pickRandom(platforms, rng);
      const members = [];
      for (let k = 0; k < size; k++) members.push(await seedOne(platform));
      await this.formGroup(members, new Date());
    }
    while (seeded.length < dto.count) await seedOne(pickRandom(platforms, rng));

    for (const { intent } of seeded) {
      const fresh = await this.intents.findById(intent._id).lean<Intent>().exec();
      await this.intentEvents.onIntentCreated(fresh ?? intent);
    }
    const userIds = seeded.map((s) => s.user._id.toString());
    this.autoResponder.configure(userIds, dto.autoRespond);
    return { userIds, intentIds: seeded.map((s) => s.intent._id.toString()) };
  }

  /** A `host_needed` group of seeds; their intents stay `active` with `groupId` (ADR 0033 #4). */
  private async formGroup(
    members: readonly { user: User; intent: Intent }[],
    now: Date,
  ): Promise<void> {
    const groupId = new Types.ObjectId();
    await this.groups.create({
      _id: groupId,
      origin: 'match',
      platform: members[0]?.intent.platform,
      hostId: null,
      hostUpiId: null,
      members: members.map(({ user, intent }) => ({
        userId: user._id,
        role: 'joiner',
        state: 'active',
        items: [],
        shareInr: 0,
        cartValueInr: intent.cartValueInr,
        gapInr: intent.freeDeliveryGapInr,
        feeSavedInr: SEED_FEE_SAVED_INR,
        payment: {
          status: 'pending',
          method: null,
          sentAt: null,
          confirmedAt: null,
          lastRemindedAt: null,
        },
        itemUnavailable: false,
        receivedAt: null,
        joinedAt: now,
        leftAt: null,
      })),
      activeCount: members.length,
      status: 'host_needed',
      version: 1,
      freeDeliveryThresholdInr: Math.max(...members.map((m) => thresholdOf(m.intent))),
      hostNeededSince: now,
    });
    const userIds = members.map((m) => m.user._id);
    await this.users
      .updateMany({ _id: { $in: userIds } }, { $set: { activeGroupId: groupId } })
      .exec();
    await this.intents
      .updateMany({ _id: { $in: members.map((m) => m.intent._id) } }, { $set: { groupId } })
      .exec();
  }

  async clear(): Promise<void> {
    const seedUsers = await this.users.find({ isSeed: true }, { _id: 1 }).lean<User[]>().exec();
    const seedIds = seedUsers.map((u) => u._id);
    const seedGroups = await this.groups
      .find({ 'members.userId': { $in: seedIds } }, { _id: 1 })
      .lean<Group[]>()
      .exec();
    const groupIds = seedGroups.map((g) => g._id);
    if (groupIds.length > 0) {
      await this.groups.deleteMany({ _id: { $in: groupIds } }).exec();
      await this.users
        .updateMany({ activeGroupId: { $in: groupIds } }, { $set: { activeGroupId: null } })
        .exec();
      await this.intents
        .updateMany({ groupId: { $in: groupIds } }, { $set: { groupId: null } })
        .exec();
    }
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
    platform: Platform,
    now: Date,
    rng: () => number,
  ): Promise<Intent> {
    const position = randomSeedPoint(dto.lat, dto.lng, rng);
    const cartValueInr = randomInt(SEED_CART_MIN_INR, SEED_CART_MAX_INR, rng);
    const threshold = pickRandom(SEED_THRESHOLDS_INR, rng);
    const created = await this.intents.create({
      userId: user._id,
      platform,
      cartValueInr,
      freeDeliveryGapInr: Math.max(0, threshold - cartValueInr),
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

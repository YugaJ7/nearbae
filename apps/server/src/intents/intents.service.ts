import { HttpStatus, Inject, Injectable, Logger } from '@nestjs/common';
import { Types } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import type { User } from '../users/user.schema';
import { INTENT_EVENTS, type IntentEventsPort } from './intent-events.port';
import { toIntentDto } from './intent.mapper';
import { INTENT_LIFETIME_MS, toIntentPoint, type Intent } from './intent.schema';
import type { IntentCreateRequestDto, IntentDto, IntentUpdateRequestDto } from './intents.dto';
import { IntentsRepository, type IntentUpdateFields } from './intents.repository';
import { type LatLng, LocationFuzzer } from './location-fuzz';
import { LocationWriteLimiter } from './location-write-limiter';

const OBJECT_ID_PATTERN = /^[a-f0-9]{24}$/;

function parseObjectId(raw: string): Types.ObjectId {
  if (!OBJECT_ID_PATTERN.test(raw)) {
    throw new AppException(
      'VALIDATION_FAILED',
      'intentId must be a 24-character hex ObjectId',
      HttpStatus.BAD_REQUEST,
    );
  }
  return new Types.ObjectId(raw);
}

function buildUpdateFields(
  dto: IntentUpdateRequestDto,
  fuzz: (position: LatLng) => LatLng,
): IntentUpdateFields {
  const fields: {
    platform?: IntentUpdateFields['platform'];
    itemName?: string;
    amountInr?: number;
    cartValueInr?: number;
    freeDeliveryThresholdInr?: number | null;
    deliveryFeeInr?: number | null;
    radiusM?: IntentUpdateFields['radiusM'];
    location?: IntentUpdateFields['location'];
    landmark?: string | null;
  } = {};

  if (dto.platform !== undefined) fields.platform = dto.platform;
  if (dto.itemName !== undefined) fields.itemName = dto.itemName;
  if (dto.amountInr !== undefined) fields.amountInr = dto.amountInr;
  if (dto.cartValueInr !== undefined) fields.cartValueInr = dto.cartValueInr;
  if (dto.freeDeliveryThresholdInr !== undefined) {
    fields.freeDeliveryThresholdInr = dto.freeDeliveryThresholdInr;
  }
  if (dto.deliveryFeeInr !== undefined) fields.deliveryFeeInr = dto.deliveryFeeInr;
  if (dto.radiusM !== undefined) fields.radiusM = dto.radiusM;
  if (dto.location !== undefined) fields.location = toIntentPoint(fuzz(dto.location));
  if (dto.landmark !== undefined) {
    fields.landmark = dto.landmark.length > 0 ? dto.landmark : null;
  }

  return fields;
}

function alreadyActive(): AppException {
  return new AppException(
    'INTENT_ALREADY_ACTIVE',
    'You already have an active intent',
    HttpStatus.CONFLICT,
  );
}

function newIntentData(
  user: User,
  dto: IntentCreateRequestDto,
  now: Date,
  location: LatLng,
): Parameters<IntentsRepository['create']>[0] {
  return {
    userId: user._id,
    mode: dto.mode,
    platform: dto.platform,
    itemName: dto.itemName,
    amountInr: dto.amountInr,
    cartValueInr: dto.cartValueInr,
    freeDeliveryThresholdInr: dto.freeDeliveryThresholdInr,
    deliveryFeeInr: dto.deliveryFeeInr,
    radiusM: dto.radiusM,
    location: toIntentPoint(location),
    landmark: dto.landmark !== undefined && dto.landmark.length > 0 ? dto.landmark : undefined,
    expiresAt: new Date(now.getTime() + INTENT_LIFETIME_MS),
  };
}

/** Business rules and lifecycle transitions for user intents (`/v1/intents*`). */
@Injectable()
export class IntentsService {
  private readonly logger = new Logger(IntentsService.name);

  constructor(
    private readonly repository: IntentsRepository,
    @Inject(INTENT_EVENTS) private readonly events: IntentEventsPort,
    private readonly locationLimiter: LocationWriteLimiter,
    private readonly locationFuzzer: LocationFuzzer,
  ) {}

  async create(user: User, dto: IntentCreateRequestDto): Promise<IntentDto> {
    if (user.activeGroupId !== undefined && user.activeGroupId !== null) {
      throw new AppException(
        'ALREADY_IN_GROUP',
        'Leave your current group before posting an intent',
        HttpStatus.CONFLICT,
      );
    }

    const now = new Date();
    await this.closeStaleIntents(user._id, now);
    if ((await this.repository.findActiveByUserId(user._id, now)) !== null) {
      throw alreadyActive();
    }

    // Reserve before the first await of the write so parallel posts cannot all pass the limit.
    const release = this.locationLimiter.reserve(user._id.toHexString(), now);
    let result: Awaited<ReturnType<IntentsRepository['create']>>;
    try {
      result = await this.repository.create(
        newIntentData(user, dto, now, this.locationFuzzer.fuzz(dto.location)),
      );
    } catch (error: unknown) {
      release();
      throw error;
    }
    if (result.kind === 'already_active') {
      release();
      throw alreadyActive();
    }

    await this.events.onIntentCreated(result.intent);
    this.logger.log({ intentId: result.intent._id.toString() }, 'Intent created');
    return toIntentDto(result.intent);
  }

  /** Closes the user's intents that expired before the sweeper ran, with their fan-out. */
  private async closeStaleIntents(userId: Types.ObjectId, now: Date): Promise<void> {
    for (const expired of await this.repository.expireStale(userId, now)) {
      await this.events.onIntentExpired(expired);
    }
  }

  async getMine(user: User): Promise<IntentDto | null> {
    const intent = await this.repository.findActiveByUserId(user._id, new Date());
    return intent === null ? null : toIntentDto(intent);
  }

  async update(user: User, rawIntentId: string, dto: IntentUpdateRequestDto): Promise<IntentDto> {
    const intentId = parseObjectId(rawIntentId);
    const fields = buildUpdateFields(dto, (position) => this.locationFuzzer.fuzz(position));
    if (Object.keys(fields).length === 0) {
      throw new AppException(
        'VALIDATION_FAILED',
        'At least one field must be provided to update an intent',
        HttpStatus.BAD_REQUEST,
      );
    }

    const now = new Date();
    const previous = await this.requireOwnedActiveIntent(user._id, intentId, now);
    // Reserve before the write so parallel location moves cannot all pass the limit.
    const release =
      fields.location !== undefined
        ? this.locationLimiter.reserve(user._id.toHexString(), now)
        : undefined;

    let updated: Intent | null;
    try {
      updated = await this.repository.updateActive(intentId, user._id, now, fields);
    } catch (error: unknown) {
      release?.();
      throw error;
    }
    if (updated === null) {
      release?.();
      throw new AppException('INTENT_NOT_ACTIVE', 'Intent is not active', HttpStatus.CONFLICT);
    }

    await this.events.onIntentUpdated(updated, previous);
    this.logger.log({ intentId: updated._id.toString() }, 'Intent updated');
    return toIntentDto(updated);
  }

  async renew(user: User, rawIntentId: string): Promise<IntentDto> {
    const intentId = parseObjectId(rawIntentId);
    const now = new Date();
    await this.requireOwnedActiveIntent(user._id, intentId, now);

    const newExpiresAt = new Date(now.getTime() + INTENT_LIFETIME_MS);
    const renewed = await this.repository.renewActive(intentId, user._id, now, newExpiresAt);
    if (renewed === null) {
      throw new AppException('INTENT_NOT_ACTIVE', 'Intent is not active', HttpStatus.CONFLICT);
    }

    await this.events.onIntentRenewed(renewed);
    this.logger.log(
      { intentId: renewed._id.toString(), renewCount: renewed.renewCount },
      'Intent renewed',
    );
    return toIntentDto(renewed);
  }

  async stop(user: User, rawIntentId: string): Promise<void> {
    const intentId = parseObjectId(rawIntentId);
    const now = new Date();
    const existing = await this.requireOwnedActiveIntent(user._id, intentId, now);

    const stopped = await this.repository.stopActive(intentId, user._id, now);
    if (stopped === null) {
      throw new AppException('INTENT_NOT_ACTIVE', 'Intent is not active', HttpStatus.CONFLICT);
    }

    // The stored doc has its location unset; the removal fan-out needs the pre-stop position to
    // find who could see this intent (viewersOf forRemoval). It never leaves the server.
    await this.events.onIntentStopped({ ...stopped, location: existing.location });
    this.logger.log({ intentId: stopped._id.toString() }, 'Intent stopped');
  }

  private async requireOwnedActiveIntent(
    userId: Types.ObjectId,
    intentId: Types.ObjectId,
    now: Date,
  ): Promise<Intent> {
    const existing = await this.repository.findById(intentId);
    if (existing === null || !existing.userId.equals(userId)) {
      // Never reveal whether an intent belonging to another user exists.
      throw new AppException('NOT_FOUND', 'Intent not found', HttpStatus.NOT_FOUND);
    }
    if (existing.status !== 'active' || existing.expiresAt.getTime() <= now.getTime()) {
      throw new AppException('INTENT_NOT_ACTIVE', 'Intent is not active', HttpStatus.CONFLICT);
    }
    return existing;
  }
}

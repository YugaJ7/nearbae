import { HttpStatus, Inject, Injectable, Logger } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { type Model, type Types, mongo } from 'mongoose';

import { AppException } from '../../common/errors/app-exception';
import { INTENT_EVENTS, type IntentEventsPort } from '../../intents/intent-events.port';
import {
  INTENT_LIFETIME_MS,
  INTENT_MODEL,
  toIntentPoint,
  type Intent,
  type RadiusM,
} from '../../intents/intent.schema';
import { toIntentDto } from '../../intents/intent.mapper';
import type { IntentDto } from '../../intents/intents.dto';
import { IntentsRepository } from '../../intents/intents.repository';
import { IntentsService } from '../../intents/intents.service';
import { LocationFuzzer } from '../../intents/location-fuzz';
import { LocationWriteLimiter } from '../../intents/location-write-limiter';
import type { User } from '../../users/user.schema';
import { notFound } from '../access/group-access';
import { GROUP_MODEL, type Group, type GroupMemberDoc } from '../group.schema';
import { requireFindMoreAllowed } from './decisions';
import type { FindMoreRequestDto } from './group-lifecycle.dto';

const DEFAULT_FIND_MORE_RADIUS_M: RadiusM = 50;
const DUPLICATE_KEY = 11000;

function isDuplicateKeyError(error: unknown): error is mongo.MongoServerError {
  return error instanceof mongo.MongoServerError && error.code === DUPLICATE_KEY;
}

function intentAlreadyActive(): AppException {
  return new AppException(
    'INTENT_ALREADY_ACTIVE',
    'You already have an active intent',
    HttpStatus.CONFLICT,
  );
}

function errorName(error: unknown): string {
  return error instanceof Error ? error.name : 'unknown';
}

/**
 * `POST /v1/groups/:groupId/find-more` (ADR 0034 #9): an active member re-posts their intent for
 * the group (cart and gap from their join snapshot), so the group shows as one Nearby entry.
 */
@Injectable()
export class FindMoreService {
  private readonly logger = new Logger(FindMoreService.name);

  constructor(
    @InjectModel(GROUP_MODEL) private readonly groups: Model<Group>,
    @InjectModel(INTENT_MODEL) private readonly intents: Model<Intent>,
    private readonly intentsRepo: IntentsRepository,
    private readonly intentsService: IntentsService,
    @Inject(INTENT_EVENTS) private readonly intentEvents: IntentEventsPort,
    private readonly locationFuzzer: LocationFuzzer,
    private readonly locationWrites: LocationWriteLimiter,
  ) {}

  async findMore(
    user: User,
    groupId: Types.ObjectId,
    dto: FindMoreRequestDto,
    now: Date = new Date(),
  ): Promise<IntentDto> {
    const group = await this.load(groupId);
    if (group === null) throw notFound();
    const me = requireFindMoreAllowed(group, user._id);
    await this.assertNoLiveIntent(user._id, now);
    const created = await this.createIntent(user._id, group, me, dto, now);
    await this.confirmGroupStillOpen(user, groupId, created);

    await this.safely(() => this.intentEvents.onIntentCreated(created));
    this.logger.log(
      { groupId: groupId.toHexString(), intentId: created._id.toHexString() },
      'Find-more intent created',
    );
    return toIntentDto(created);
  }

  private load(groupId: Types.ObjectId): Promise<Group | null> {
    return this.groups.findById(groupId).lean<Group>().exec();
  }

  private async assertNoLiveIntent(userId: Types.ObjectId, now: Date): Promise<void> {
    for (const expired of await this.intentsRepo.expireStale(userId, now)) {
      await this.safely(() => this.intentEvents.onIntentExpired(expired));
    }
    if ((await this.intentsRepo.findActiveByUserId(userId, now)) !== null) {
      throw intentAlreadyActive();
    }
  }

  private async createIntent(
    userId: Types.ObjectId,
    group: Group,
    me: GroupMemberDoc,
    dto: FindMoreRequestDto,
    now: Date,
  ): Promise<Intent> {
    // Same location-write budget as POST /intents (ADR 0031 #13): no fuzz harvesting via find-more.
    const release = this.locationWrites.reserve(userId.toHexString(), now);
    const fuzzed = this.locationFuzzer.fuzz(dto.location);
    try {
      const doc = await this.intents.create({
        userId,
        groupId: group._id,
        platform: group.platform,
        cartValueInr: me.cartValueInr,
        freeDeliveryGapInr: me.gapInr,
        radiusM: DEFAULT_FIND_MORE_RADIUS_M,
        location: toIntentPoint(fuzzed),
        landmark: dto.landmark !== undefined && dto.landmark.length > 0 ? dto.landmark : null,
        status: 'active',
        renewCount: 0,
        expiresAt: new Date(now.getTime() + INTENT_LIFETIME_MS),
      });
      return doc.toObject();
    } catch (error: unknown) {
      release();
      if (isDuplicateKeyError(error)) throw intentAlreadyActive();
      throw error;
    }
  }

  /**
   * The group may have closed, filled or been ordered between the first check and the insert, and
   * a close only ends the intents that existed when it ran. So re-check after the insert: if the
   * group no longer takes find-more, end the new intent and fail with the same error the first
   * check would give now (404 for a missing group).
   */
  private async confirmGroupStillOpen(
    user: User,
    groupId: Types.ObjectId,
    intent: Intent,
  ): Promise<void> {
    const fresh = await this.load(groupId);
    try {
      requireFindMoreAllowed(fresh, user._id);
    } catch (error: unknown) {
      await this.endIntent(user, intent);
      this.logger.warn(
        { groupId: groupId.toHexString(), intentId: intent._id.toHexString() },
        'Find-more lost a race with a group change; intent ended',
      );
      throw error;
    }
  }

  /** Through the intents service, so the nearby fan-out and pending requests are handled too. */
  private async endIntent(user: User, intent: Intent): Promise<void> {
    try {
      await this.intentsService.stop(user, intent._id.toHexString());
    } catch (error: unknown) {
      // The close procedure may already have ended it.
      if (error instanceof AppException && error.code === 'INTENT_NOT_ACTIVE') return;
      this.logger.warn(
        { intentId: intent._id.toHexString(), err: errorName(error) },
        'ending the find-more intent failed',
      );
    }
  }

  private async safely(fn: () => void | Promise<void>): Promise<void> {
    try {
      await fn();
    } catch (error: unknown) {
      this.logger.warn({ err: errorName(error) }, 'intent event side-effect failed');
    }
  }
}

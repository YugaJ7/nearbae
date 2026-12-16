import { HttpStatus, Injectable, Logger } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import type { Model } from 'mongoose';

import { AppException } from '../common/errors/app-exception';
import { toIntentDto } from '../intents/intent.mapper';
import { IntentsRepository } from '../intents/intents.repository';
import { USER_MODEL, type User } from '../users/user.schema';
import {
  toNearbyPersonDto,
  type NearbyAuthor,
  type NearbyPersonDto,
  type NearbyResponseDto,
} from './nearby.mapper';
import { NearbyVisibilityService } from './visibility/nearby-visibility.service';

export const NEARBY_LIMIT_DEFAULT = 20;
export const NEARBY_LIMIT_MAX = 50;

/** Serves `GET /v1/nearby` using `NearbyVisibilityService` and author public profiles. */
@Injectable()
export class NearbyService {
  private readonly logger = new Logger(NearbyService.name);

  constructor(
    private readonly intents: IntentsRepository,
    private readonly visibility: NearbyVisibilityService,
    @InjectModel(USER_MODEL) private readonly users: Model<User>,
  ) {}

  async listNearby(viewer: User, limit: number = NEARBY_LIMIT_DEFAULT): Promise<NearbyResponseDto> {
    const now = new Date();
    const viewerIntent = await this.intents.findActiveByUserId(viewer._id, now);
    if (viewerIntent === null) {
      throw new AppException(
        'INTENT_REQUIRED',
        'Post a live intent to see people nearby',
        HttpStatus.CONFLICT,
      );
    }

    const visible = await this.visibility.visibleTo(viewerIntent, now);
    const capped = visible.slice(0, limit);
    const items = await this.mapVisibleIntents(capped);

    this.logger.debug(`Listed ${items.length} nearby intents for user ${viewer._id.toString()}`);

    return {
      myIntent: toIntentDto(viewerIntent),
      items,
      pendingOutgoing: 0,
    };
  }

  private async mapVisibleIntents(
    visible: readonly Awaited<ReturnType<NearbyVisibilityService['visibleTo']>>[number][],
  ): Promise<NearbyPersonDto[]> {
    if (visible.length === 0) {
      return [];
    }

    const authorIds = visible.map((entry) => entry.intent.userId);
    const authors = await this.users
      .find({ _id: { $in: authorIds } }, { name: 1, avatar: 1, stats: 1 })
      .lean<NearbyAuthor[]>()
      .exec();

    const authorById = new Map<string, NearbyAuthor>(
      authors.map((author) => [author._id.toString(), author]),
    );

    const items: NearbyPersonDto[] = [];
    for (const entry of visible) {
      const author = authorById.get(entry.intent.userId.toString());
      if (author !== undefined) {
        items.push(toNearbyPersonDto(entry, author));
      }
    }
    return items;
  }
}

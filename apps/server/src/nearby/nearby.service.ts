import { HttpStatus, Injectable, Logger } from '@nestjs/common';

import { AppException } from '../common/errors/app-exception';
import { toIntentDto } from '../intents/intent.mapper';
import { IntentsRepository } from '../intents/intents.repository';
import type { User } from '../users/user.schema';
import type { NearbyResponseDto } from './nearby.mapper';
import { NearbyEntriesService } from './visibility/nearby-entries.service';

export const NEARBY_LIMIT_DEFAULT = 20;
export const NEARBY_LIMIT_MAX = 50;

/** Serves `GET /v1/nearby`: same-platform people and open groups (ADR 0033 #2, #4). */
@Injectable()
export class NearbyService {
  private readonly logger = new Logger(NearbyService.name);

  constructor(
    private readonly intents: IntentsRepository,
    private readonly entries: NearbyEntriesService,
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

    const items = (await this.entries.listFor(viewerIntent, now)).slice(0, limit);
    this.logger.debug({ count: items.length }, 'Listed nearby entries');

    return {
      myIntent: toIntentDto(viewerIntent),
      items,
      pendingOutgoing: 0,
    };
  }
}

import { Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import type { Model, Types } from 'mongoose';

import { REQUEST_MODEL, type Request } from '../../requests/request.schema';
import type { HiddenTargetLookup } from './visibility.ports';

/** A request that ended this way hides its receiver from the sender's current search (SPEC §13, ADR 0032 #7). */
const HIDING_STATUSES = ['declined', 'expired'] as const;

@Injectable()
export class MongoHiddenTargetLookup implements HiddenTargetLookup {
  constructor(@InjectModel(REQUEST_MODEL) private readonly requests: Model<Request>) {}

  async hiddenAuthorsFor(viewerIntentId: Types.ObjectId): Promise<ReadonlySet<string>> {
    const ids = await this.requests
      .distinct('toUserId', { fromIntentId: viewerIntentId, status: { $in: HIDING_STATUSES } })
      .exec();
    return new Set(ids.map((id: Types.ObjectId) => id.toHexString()));
  }

  async viewerIntentsHidingAuthor(authorUserId: Types.ObjectId): Promise<ReadonlySet<string>> {
    const ids = await this.requests
      .distinct('fromIntentId', { toUserId: authorUserId, status: { $in: HIDING_STATUSES } })
      .exec();
    return new Set(ids.map((id: Types.ObjectId) => id.toHexString()));
  }
}

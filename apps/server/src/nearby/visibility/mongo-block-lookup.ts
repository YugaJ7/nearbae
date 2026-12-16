import { Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import type { Model, Types } from 'mongoose';

import { BLOCK_MODEL, type Block } from './block.schema';
import type { BlockLookup } from './visibility.ports';

@Injectable()
export class MongoBlockLookup implements BlockLookup {
  constructor(@InjectModel(BLOCK_MODEL) private readonly blocks: Model<Block>) {}

  async blockedEitherWay(userId: Types.ObjectId): Promise<ReadonlySet<string>> {
    const rows = await this.blocks
      .find({ $or: [{ userId }, { blockedUserId: userId }] }, { userId: 1, blockedUserId: 1 })
      .lean<Pick<Block, 'userId' | 'blockedUserId'>[]>()
      .exec();
    const own = userId.toHexString();
    const result = new Set<string>();
    for (const row of rows) {
      const a = row.userId.toHexString();
      const b = row.blockedUserId.toHexString();
      result.add(a === own ? b : a);
    }
    return result;
  }
}

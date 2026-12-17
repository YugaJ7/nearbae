import { type Model, Types } from 'mongoose';

import type { Request } from '../../requests/request.schema';
import { MongoHiddenTargetLookup } from './mongo-hidden-target-lookup';

describe('MongoHiddenTargetLookup', () => {
  function setup(distinctResult: Types.ObjectId[]) {
    const exec = jest.fn().mockResolvedValue(distinctResult);
    const distinct = jest.fn().mockReturnValue({ exec });
    const lookup = new MongoHiddenTargetLookup({ distinct } as unknown as Model<Request>);
    return { lookup, distinct, exec };
  }

  it('hiddenAuthorsFor queries distinct toUserId for declined/expired requests and maps to hex strings', async () => {
    const intentId = new Types.ObjectId();
    const hiddenA = new Types.ObjectId();
    const hiddenB = new Types.ObjectId();
    const { lookup, distinct } = setup([hiddenA, hiddenB]);

    const result = await lookup.hiddenAuthorsFor(intentId);

    expect(distinct).toHaveBeenCalledWith('toUserId', {
      fromIntentId: intentId,
      status: { $in: ['declined', 'expired'] },
    });
    expect(result).toEqual(new Set([hiddenA.toHexString(), hiddenB.toHexString()]));
  });

  it('hiddenAuthorsFor returns an empty set when no requests match', async () => {
    const { lookup } = setup([]);

    const result = await lookup.hiddenAuthorsFor(new Types.ObjectId());

    expect(result.size).toBe(0);
  });

  it('viewerIntentsHidingAuthor queries distinct fromIntentId for declined/expired requests', async () => {
    const authorId = new Types.ObjectId();
    const viewerIntentId = new Types.ObjectId();
    const { lookup, distinct } = setup([viewerIntentId]);

    const result = await lookup.viewerIntentsHidingAuthor(authorId);

    expect(distinct).toHaveBeenCalledWith('fromIntentId', {
      toUserId: authorId,
      status: { $in: ['declined', 'expired'] },
    });
    expect(result).toEqual(new Set([viewerIntentId.toHexString()]));
  });

  it('viewerIntentsHidingAuthor returns an empty set when no requests match', async () => {
    const { lookup } = setup([]);

    const result = await lookup.viewerIntentsHidingAuthor(new Types.ObjectId());

    expect(result.size).toBe(0);
  });
});

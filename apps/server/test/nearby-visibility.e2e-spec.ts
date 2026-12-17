import mongoose, { type Connection, type Model, Types } from 'mongoose';

import {
  INTENT_MODEL,
  type Intent,
  IntentSchema,
  type RadiusM,
} from '../src/intents/intent.schema';
import { NearbyVisibilityService } from '../src/nearby/visibility/nearby-visibility.service';
import type {
  BlockLookup,
  GroupPeerLookup,
  HiddenTargetLookup,
} from '../src/nearby/visibility/visibility.ports';
import { USER_MODEL, type User, UserSchema } from '../src/users/user.schema';

/** Real MongoDB ($geoNear needs the 2dsphere index); ports are in-memory fakes. */
const ORIGIN = { lat: 28.6331, lng: 77.4465 };
const METRES_PER_DEG_LAT = 111_320;
const NOW = new Date('2026-12-14T12:00:00Z');
const LATER = new Date(NOW.getTime() + 20 * 60_000);

class FakeBlocks implements BlockLookup {
  pairs: [string, string][] = [];
  blockedEitherWay(userId: Types.ObjectId): Promise<ReadonlySet<string>> {
    const id = userId.toHexString();
    const out = new Set<string>();
    for (const [a, b] of this.pairs) {
      if (a === id) out.add(b);
      if (b === id) out.add(a);
    }
    return Promise.resolve(out);
  }
}
class FakePeers implements GroupPeerLookup {
  peers = new Map<string, Set<string>>();
  groupPeersOf(userId: Types.ObjectId): Promise<ReadonlySet<string>> {
    return Promise.resolve(this.peers.get(userId.toHexString()) ?? new Set());
  }
}
class FakeHidden implements HiddenTargetLookup {
  /** viewerIntentId → hidden author user ids */
  hidden = new Map<string, Set<string>>();
  hiddenAuthorsFor(viewerIntentId: Types.ObjectId): Promise<ReadonlySet<string>> {
    return Promise.resolve(this.hidden.get(viewerIntentId.toHexString()) ?? new Set());
  }
  viewerIntentsHidingAuthor(authorUserId: Types.ObjectId): Promise<ReadonlySet<string>> {
    const id = authorUserId.toHexString();
    const out = new Set<string>();
    for (const [intentId, authors] of this.hidden) if (authors.has(id)) out.add(intentId);
    return Promise.resolve(out);
  }
}

describe('NearbyVisibilityService (ADR 0031 visibility rule)', () => {
  let conn: Connection;
  let intents: Model<Intent>;
  let users: Model<User>;
  let blocks: FakeBlocks;
  let peers: FakePeers;
  let hidden: FakeHidden;
  let service: NearbyVisibilityService;

  beforeAll(async () => {
    conn = await mongoose
      .createConnection(process.env.MONGODB_URI ?? '', { dbName: 'nearbae-visibility-test' })
      .asPromise();
    intents = conn.model<Intent>(INTENT_MODEL, IntentSchema);
    users = conn.model<User>(USER_MODEL, UserSchema);
    await intents.createIndexes();
  });

  afterAll(async () => {
    await conn.dropDatabase();
    await conn.close();
  });

  beforeEach(async () => {
    await intents.collection.deleteMany({});
    await users.collection.deleteMany({});
    blocks = new FakeBlocks();
    peers = new FakePeers();
    hidden = new FakeHidden();
    service = new NearbyVisibilityService(intents, users, blocks, peers, hidden);
  });

  async function addUser(
    overrides: { status?: string; hiddenFromNearby?: boolean } = {},
  ): Promise<Types.ObjectId> {
    const _id = new Types.ObjectId();
    await users.collection.insertOne({
      _id,
      status: overrides.status ?? 'active',
      moderation: { openReportCount: 0, hiddenFromNearby: overrides.hiddenFromNearby ?? false },
    });
    return _id;
  }

  async function addIntent(
    userId: Types.ObjectId,
    northM: number,
    opts: {
      radiusM?: RadiusM;
      platform?: string;
      status?: string;
      expiresAt?: Date;
      createdAt?: Date;
    } = {},
  ): Promise<Intent> {
    const _id = new Types.ObjectId();
    const doc = {
      _id,
      userId,
      groupId: null,
      platform: opts.platform ?? 'blinkit',
      cartValueInr: 40,
      freeDeliveryGapInr: 50,
      radiusM: opts.radiusM ?? 50,
      location: {
        type: 'Point',
        coordinates: [ORIGIN.lng, ORIGIN.lat + northM / METRES_PER_DEG_LAT],
      },
      landmark: null,
      status: opts.status ?? 'active',
      renewCount: 0,
      expiresAt: opts.expiresAt ?? LATER,
      createdAt: opts.createdAt ?? NOW,
      updatedAt: NOW,
    };
    await intents.collection.insertOne(doc);
    const stored = await intents.findById(_id).lean<Intent>().exec();
    if (stored === null) throw new Error('intent not stored');
    return stored;
  }

  async function viewer(radiusM: RadiusM = 50, platform = 'blinkit'): Promise<Intent> {
    return addIntent(await addUser(), 0, { radiusM, platform });
  }

  const ids = (rows: readonly { intent: Intent }[]): string[] =>
    rows.map((r) => r.intent._id.toHexString());

  it('shows an author inside both radii and hides one outside the viewer radius', async () => {
    const v = await viewer(50);
    const near = await addIntent(await addUser(), 30);
    await addIntent(await addUser(), 70);
    expect(ids(await service.visibleTo(v, NOW))).toEqual([near._id.toHexString()]);
  });

  it('applies the mutual radius: the author range must reach the viewer', async () => {
    const v = await viewer(500);
    await addIntent(await addUser(), 120, { radiusM: 50 });
    const wide = await addIntent(await addUser(), 150, { radiusM: 200 });
    expect(ids(await service.visibleTo(v, NOW))).toEqual([wide._id.toHexString()]);
  });

  it('never returns my own intent', async () => {
    const v = await viewer(50);
    expect(await service.visibleTo(v, NOW)).toEqual([]);
  });

  it('hides blocked users in both directions', async () => {
    const v = await viewer(100);
    const blockedByMe = await addUser();
    const blockedMe = await addUser();
    await addIntent(blockedByMe, 20);
    await addIntent(blockedMe, 25);
    blocks.pairs.push([v.userId.toHexString(), blockedByMe.toHexString()]);
    blocks.pairs.push([blockedMe.toHexString(), v.userId.toHexString()]);
    expect(await service.visibleTo(v, NOW)).toEqual([]);
  });

  it('hides people already in a group with me and authors hidden for this search', async () => {
    const v = await viewer(100);
    const peer = await addUser();
    const declined = await addUser();
    await addIntent(peer, 20);
    await addIntent(declined, 25);
    peers.peers.set(v.userId.toHexString(), new Set([peer.toHexString()]));
    hidden.hidden.set(v._id.toHexString(), new Set([declined.toHexString()]));
    expect(await service.visibleTo(v, NOW)).toEqual([]);
  });

  it('hides suspended, deleted and moderation-hidden authors', async () => {
    const v = await viewer(100);
    await addIntent(await addUser({ status: 'suspended' }), 10);
    await addIntent(await addUser({ status: 'deleted' }), 15);
    await addIntent(await addUser({ hiddenFromNearby: true }), 20);
    expect(await service.visibleTo(v, NOW)).toEqual([]);
  });

  it('hides intents that are not active or already past expiresAt', async () => {
    const v = await viewer(100);
    await addIntent(await addUser(), 10, { status: 'cancelled' });
    await addIntent(await addUser(), 15, { expiresAt: new Date(NOW.getTime() - 1000) });
    expect(await service.visibleTo(v, NOW)).toEqual([]);
  });

  it('returns rounded distances and never the location', async () => {
    const v = await viewer(100);
    await addIntent(await addUser(), 28);
    const [row] = await service.visibleTo(v, NOW);
    expect(row).toBeDefined();
    expect(row?.distanceM).toBe(30);
    expect(row?.intent.location).toBeUndefined();
  });

  it('returns only the same platform (ADR 0033 #2), closest then most recent', async () => {
    const v = await viewer(100, 'zepto');
    const otherNear = await addIntent(await addUser(), 10, { radiusM: 100 });
    const sameFar = await addIntent(await addUser(), 80, { radiusM: 100, platform: 'zepto' });
    const sameNearOld = await addIntent(await addUser(), 40, {
      radiusM: 100,
      platform: 'zepto',
      createdAt: new Date(NOW.getTime() - 60_000),
    });
    expect(ids(await service.visibleTo(v, NOW))).toEqual([
      sameNearOld._id.toHexString(),
      sameFar._id.toHexString(),
    ]);
    expect(ids(await service.visibleTo(v, NOW))).not.toContain(otherNear._id.toHexString());
  });

  it('rejects a viewer without a live intent (INTENT_REQUIRED)', async () => {
    const dead = await addIntent(await addUser(), 0, { status: 'expired' });
    await expect(service.visibleTo(dead, NOW)).rejects.toMatchObject({ code: 'INTENT_REQUIRED' });
  });

  describe('viewersOf (fan-out direction)', () => {
    it('returns viewers inside both radii, minus blocked and hiding viewers', async () => {
      const author = await addIntent(await addUser(), 0, { radiusM: 200 });
      const ok = await addIntent(await addUser(), 40, { radiusM: 50 });
      await addIntent(await addUser(), 120, { radiusM: 50 }); // viewer radius too small
      const blockedUser = await addUser();
      await addIntent(blockedUser, 30);
      blocks.pairs.push([blockedUser.toHexString(), author.userId.toHexString()]);
      const hiding = await addIntent(await addUser(), 35);
      hidden.hidden.set(hiding._id.toHexString(), new Set([author.userId.toHexString()]));
      const viewers = await service.viewersOf(author, NOW);
      expect(viewers.map((m) => m.viewerIntent._id.toHexString())).toEqual([ok._id.toHexString()]);
      expect(viewers[0]?.distanceM).toBe(40);
      expect(viewers[0]?.viewerIntent.location).toBeUndefined();
    });

    it('notifies nobody about a moderation-hidden or inactive author', async () => {
      const hiddenAuthor = await addIntent(await addUser({ hiddenFromNearby: true }), 0);
      await addIntent(await addUser(), 10);
      expect(await service.viewersOf(hiddenAuthor, NOW)).toEqual([]);
    });

    it('finds viewers of a just-ended intent from its snapshot when forRemoval is set', async () => {
      const author = await addIntent(await addUser(), 0);
      const v = await addIntent(await addUser(), 10);
      const ended = { ...author, status: 'cancelled' as const };
      await expect(service.viewersOf(ended, NOW)).rejects.toMatchObject({
        code: 'INTENT_REQUIRED',
      });
      const viewers = await service.viewersOf(ended, NOW, { forRemoval: true });
      expect(viewers.map((m) => m.viewerIntent._id.toHexString())).toEqual([v._id.toHexString()]);
      const noLocation: Intent = { ...ended, location: undefined };
      expect(await service.viewersOf(noLocation, NOW, { forRemoval: true })).toEqual([]);
    });

    it('still notifies a moderation-hidden viewer (hidden, not blinded)', async () => {
      const author = await addIntent(await addUser(), 0);
      const v = await addIntent(await addUser({ hiddenFromNearby: true }), 10);
      const viewers = await service.viewersOf(author, NOW);
      expect(viewers.map((m) => m.viewerIntent._id.toHexString())).toEqual([v._id.toHexString()]);
    });
  });
});

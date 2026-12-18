import { HttpStatus, Inject, Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { type Model, type PipelineStage, Types } from 'mongoose';

import { AppException } from '../../common/errors/app-exception';
import { INTENT_MODEL, MAX_RADIUS_M, type Intent } from '../../intents/intent.schema';
import { USER_MODEL, type User } from '../../users/user.schema';
import { roundDistanceM } from './distance-rounding';
import {
  BLOCK_LOOKUP,
  type BlockLookup,
  GROUP_PEER_LOOKUP,
  type GroupPeerLookup,
  HIDDEN_TARGET_LOOKUP,
  type HiddenTargetLookup,
} from './visibility.ports';

/** Upper bound on one nearby list (the radar shows far fewer). */
export const NEARBY_MAX_RESULTS = 100;
/** Upper bound on one fan-out (viewers notified about one intent). */
export const FANOUT_MAX_VIEWERS = 500;

/** One intent the viewer may see. `rawDistanceM` stays on the server; only `distanceM` is shown. */
export interface VisibleIntent {
  readonly intent: Intent;
  readonly rawDistanceM: number;
  readonly distanceM: number;
}

/** One viewer who may see an author's intent (used by the `nearby.changed` fan-out). */
export interface ViewerMatch {
  readonly viewerIntent: Intent;
  readonly rawDistanceM: number;
  readonly distanceM: number;
}

type GeoRow = Intent & { readonly rawDistanceM: number };

export interface ViewersOfOptions {
  /**
   * For `nearby.changed {removed}`: pass the in-memory snapshot taken **before** the intent left
   * `active` (it still carries `location`); the author's liveness is not re-checked.
   */
  readonly forRemoval?: boolean;
}

/**
 * The nearby visibility rule (state-machines §1 as amended by ADR 0031), applied in both directions:
 * - both intents `active` and unexpired, on the same platform (ADR 0033 #2);
 * - `distance <= viewer.radiusM` **and** `distance <= author.radiusM` (mutual radius);
 * - no block in either direction;
 * - not already in a group together;
 * - author not hidden for the viewer's current intent (declined / expired request);
 * - author account `active` and not `moderation.hiddenFromNearby`.
 * Coordinates never leave this service; callers get rounded distances.
 */
@Injectable()
export class NearbyVisibilityService {
  constructor(
    @InjectModel(INTENT_MODEL) private readonly intents: Model<Intent>,
    @InjectModel(USER_MODEL) private readonly users: Model<User>,
    @Inject(BLOCK_LOOKUP) private readonly blocks: BlockLookup,
    @Inject(GROUP_PEER_LOOKUP) private readonly groupPeers: GroupPeerLookup,
    @Inject(HIDDEN_TARGET_LOOKUP) private readonly hidden: HiddenTargetLookup,
  ) {}

  /** True when either user blocked the other (checked again at accept time, ADR 0032 #5). */
  async blockedBetween(a: Types.ObjectId, b: Types.ObjectId): Promise<boolean> {
    return (await this.blocks.blockedEitherWay(a)).has(b.toHexString());
  }

  /**
   * Users the viewer may not see: themselves, blocks both ways, their group peers and the authors
   * hidden for this search. A group with any of them as an active member is hidden as a whole.
   */
  async excludedUserIdsFor(viewer: Intent): Promise<Set<string>> {
    const [blocked, peers, hiddenAuthors] = await Promise.all([
      this.blocks.blockedEitherWay(viewer.userId),
      this.groupPeers.groupPeersOf(viewer.userId),
      this.hidden.hiddenAuthorsFor(viewer._id),
    ]);
    return new Set([viewer.userId.toHexString(), ...blocked, ...peers, ...hiddenAuthors]);
  }

  /**
   * The reverse of {@link excludedUserIdsFor} for a whole group: users blocked with any member,
   * and viewer intents that hid any member for their search. Such viewers never see the group.
   */
  async excludedByMembers(
    memberUserIds: readonly Types.ObjectId[],
  ): Promise<{ readonly userIds: Set<string>; readonly viewerIntentIds: Set<string> }> {
    const userIds = new Set<string>();
    const viewerIntentIds = new Set<string>();
    for (const memberId of memberUserIds) {
      const [blocked, hiding] = await Promise.all([
        this.blocks.blockedEitherWay(memberId),
        this.hidden.viewerIntentsHidingAuthor(memberId),
      ]);
      blocked.forEach((id) => userIds.add(id));
      hiding.forEach((id) => viewerIntentIds.add(id));
    }
    return { userIds, viewerIntentIds };
  }

  /**
   * Same-platform intents the viewer may see (ADR 0033 #2), closest first then most recent. The
   * Nearby list groups and re-sorts them (`NearbyEntriesService`).
   */
  async visibleTo(viewer: Intent, now: Date = new Date()): Promise<VisibleIntent[]> {
    const location = this.requireLive(viewer, now);
    const excludedUserIds = toObjectIds([...(await this.excludedUserIdsFor(viewer))]);

    const pipeline: PipelineStage[] = [
      {
        $geoNear: {
          near: { type: 'Point', coordinates: [...location.coordinates] },
          key: 'location',
          distanceField: 'rawDistanceM',
          spherical: true,
          maxDistance: viewer.radiusM,
          query: {
            status: 'active',
            expiresAt: { $gt: now },
            platform: viewer.platform,
            userId: { $nin: excludedUserIds },
          },
        },
      },
      // Mutual radius: the author's own range must reach the viewer too.
      { $match: { $expr: { $lte: ['$rawDistanceM', '$radiusM'] } } },
      ...activeAuthorStages(),
      { $limit: NEARBY_MAX_RESULTS },
    ];

    const rows = await this.intents.aggregate<GeoRow>(pipeline).exec();
    return rows
      .map(({ rawDistanceM, ...intent }) => ({
        intent: intent,
        rawDistanceM,
        distanceM: roundDistanceM(rawDistanceM),
      }))
      .sort((a, b) => a.distanceM - b.distanceM || +b.intent.createdAt - +a.intent.createdAt);
  }

  /**
   * Viewers who may see `author` right now (reverse direction of {@link visibleTo}). For a `removed`
   * event, call this **before** the author's location is unset.
   */
  async viewersOf(
    author: Intent,
    now: Date = new Date(),
    options: ViewersOfOptions = {},
  ): Promise<ViewerMatch[]> {
    const location = options.forRemoval === true ? author.location : this.requireLive(author, now);
    if (location === undefined) {
      return [];
    }
    // A removal must reach everyone who may still show the card, even if the author has since
    // been hidden, suspended, blocked or grouped: removing a card never reveals anything.
    const forRemoval = options.forRemoval === true;
    if (!forRemoval) {
      const authorUser = await this.users
        .findById(author.userId, { status: 1, moderation: 1 })
        .lean<Pick<User, 'status' | 'moderation'>>()
        .exec();
      if (authorUser?.status !== 'active' || authorUser.moderation.hiddenFromNearby) {
        return [];
      }
    }

    const [blocked, peers, hidingIntentIds] = forRemoval
      ? [[], [], []]
      : await Promise.all([
          this.blocks.blockedEitherWay(author.userId),
          this.groupPeers.groupPeersOf(author.userId),
          this.hidden.viewerIntentsHidingAuthor(author.userId),
        ]);
    const excludedUserIds = toObjectIds([author.userId.toHexString(), ...blocked, ...peers]);

    const pipeline: PipelineStage[] = [
      {
        $geoNear: {
          near: { type: 'Point', coordinates: [...location.coordinates] },
          key: 'location',
          distanceField: 'rawDistanceM',
          spherical: true,
          maxDistance: Math.min(author.radiusM, MAX_RADIUS_M),
          query: {
            status: 'active',
            expiresAt: { $gt: now },
            platform: author.platform,
            userId: { $nin: excludedUserIds },
            _id: { $nin: toObjectIds([...hidingIntentIds]) },
          },
        },
      },
      { $match: { $expr: { $lte: ['$rawDistanceM', '$radiusM'] } } },
      ...activeUserStages(),
      { $limit: FANOUT_MAX_VIEWERS },
    ];

    const rows = await this.intents.aggregate<GeoRow>(pipeline).exec();
    return rows.map(({ rawDistanceM, ...viewerIntent }) => ({
      viewerIntent: viewerIntent,
      rawDistanceM,
      distanceM: roundDistanceM(rawDistanceM),
    }));
  }

  private requireLive(intent: Intent, now: Date): NonNullable<Intent['location']> {
    if (intent.status !== 'active' || intent.location === undefined || intent.expiresAt <= now) {
      throw new AppException(
        'INTENT_REQUIRED',
        'Post a live intent to see people nearby',
        HttpStatus.CONFLICT,
      );
    }
    return intent.location;
  }
}

function toObjectIds(hexIds: readonly string[]): Types.ObjectId[] {
  return [...new Set(hexIds)]
    .filter((id) => Types.ObjectId.isValid(id))
    .map((id) => new Types.ObjectId(id));
}

/** Keeps rows whose user is `active`; `hideModerated` also drops `hiddenFromNearby` authors. */
function userFilterStages(hideModerated: boolean): PipelineStage[] {
  const match: Record<string, unknown> = { status: 'active' };
  if (hideModerated) {
    match['moderation.hiddenFromNearby'] = { $ne: true };
  }
  return [
    {
      $lookup: {
        from: 'users',
        localField: 'userId',
        foreignField: '_id',
        pipeline: [{ $match: match }, { $project: { _id: 1 } }],
        as: 'visibleUser',
      },
    },
    { $match: { 'visibleUser.0': { $exists: true } } },
    { $project: { visibleUser: 0, location: 0 } },
  ];
}

/** Authors: active and not hidden by moderation. */
function activeAuthorStages(): PipelineStage[] {
  return userFilterStages(true);
}

/** Viewers: active (a moderated user is hidden from others, not blinded). */
function activeUserStages(): PipelineStage[] {
  return userFilterStages(false);
}

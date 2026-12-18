import { Injectable } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import { type Model, Types } from 'mongoose';

import { GROUP_MODEL, type Group } from '../../groups/group.schema';
import { INTENT_MODEL, type Intent } from '../../intents/intent.schema';
import { USER_MODEL, type User } from '../../users/user.schema';
import {
  type NearbyAuthor,
  type NearbyPersonDto,
  toNearbyGroupDto,
  toNearbyPersonDto,
} from '../nearby.mapper';
import {
  activeMemberIds,
  foldSightings,
  type GroupForNearby,
  hasHiddenMember,
  isRecruiting,
  MEMBER_STANDING_PROJECTION,
  type MemberStanding,
  type MemberSighting,
  summariseGroup,
} from './nearby-entries';
import { compareNearby } from './nearby-sort';
import { NearbyVisibilityService, type ViewerMatch } from './nearby-visibility.service';

const GROUP_PROJECTION = {
  status: 1,
  activeCount: 1,
  members: 1,
  hostId: 1,
  freeDeliveryThresholdInr: 1,
} as const;
const AUTHOR_PROJECTION = { name: 1, avatar: 1, stats: 1, ...MEMBER_STANDING_PROJECTION } as const;

/** An author with the account standing a group blip needs (ADR 0033 #2: moderation never leaks). */
type EntryAuthor = NearbyAuthor & MemberStanding;

/** One viewer of a group blip, for the `nearby.changed` fan-out. */
export interface GroupViewer {
  readonly viewerIntent: Intent;
  readonly person: NearbyPersonDto;
}

/** Who sees an open group right now, and its live member intents. */
export interface GroupAudience {
  readonly memberIntents: readonly Intent[];
  readonly viewers: ReadonlyMap<string, GroupViewer>;
}

/**
 * Builds Nearby entries on top of the visibility rule (ADR 0033 #2, #4): people are shown one by
 * one, and the live intents of an open group fold into ONE `kind: group` entry. A group is hidden
 * as a whole when any active member is excluded for the viewer (block, hidden, own group).
 */
@Injectable()
export class NearbyEntriesService {
  constructor(
    private readonly visibility: NearbyVisibilityService,
    @InjectModel(GROUP_MODEL) private readonly groups: Model<Group>,
    @InjectModel(INTENT_MODEL) private readonly intents: Model<Intent>,
    @InjectModel(USER_MODEL) private readonly users: Model<User>,
  ) {}

  /** The viewer's Nearby list, sorted `closesMyGap` → closest → most recent. */
  async listFor(viewer: Intent, now: Date = new Date()): Promise<NearbyPersonDto[]> {
    const [visible, excluded] = await Promise.all([
      this.visibility.visibleTo(viewer, now),
      this.visibility.excludedUserIdsFor(viewer),
    ]);
    const groupsById = await this.loadRecruiting(
      visible.flatMap((v) => (v.intent.groupId != null ? [v.intent.groupId] : [])),
    );

    const persons = visible.filter((v) => v.intent.groupId == null);
    const sightingsByGroup = new Map<string, MemberSighting[]>();
    for (const v of visible) {
      const groupId = v.intent.groupId?.toHexString();
      if (groupId === undefined) continue;
      const group = groupsById.get(groupId);
      if (group === undefined || activeMemberIds(group).some((id) => excluded.has(id))) continue;
      sightingsByGroup.set(groupId, [...(sightingsByGroup.get(groupId) ?? []), v]);
    }

    const names = await this.loadAuthors([
      ...persons.map((p) => p.intent.userId.toHexString()),
      ...[...sightingsByGroup.keys()].flatMap((id) =>
        activeMemberIds(groupsById.get(id) as GroupForNearby),
      ),
    ]);
    // A group with a suspended, deleted or moderation-hidden member is hidden as a whole.
    const groupIds = [...sightingsByGroup.keys()].filter(
      (id) => !hasHiddenMember(groupsById.get(id) as GroupForNearby, names),
    );
    const gap = viewer.freeDeliveryGapInr;
    const items: NearbyPersonDto[] = [];
    for (const p of persons) {
      const author = names.get(p.intent.userId.toHexString());
      if (author !== undefined) items.push(toNearbyPersonDto(p, author, gap));
    }
    for (const groupId of groupIds) {
      const sighting = foldSightings(sightingsByGroup.get(groupId) ?? []);
      const group = groupsById.get(groupId);
      if (sighting === null || group === undefined) continue;
      const summary = summariseGroup(group, nameMap(names));
      items.push(toNearbyGroupDto(summary, sighting.anchor, sighting.distanceM, gap));
    }
    const sortKey = (i: NearbyPersonDto) => ({
      closesMyGap: i.closesMyGap,
      distanceM: i.distanceM,
      postedAt: new Date(i.postedAt),
    });
    return items.sort((a, b) => compareNearby(sortKey(a), sortKey(b)));
  }

  /**
   * Everyone who sees the group's blip now, with their entry (null when the group is gone, full
   * or no longer recruiting). Used by the fan-out after a match, a join or a member's edit.
   */
  async audienceOf(groupId: Types.ObjectId, now: Date = new Date()): Promise<GroupAudience | null> {
    const group = (await this.loadRecruiting([groupId])).get(groupId.toHexString());
    if (group === undefined) return null;
    const memberIntents = await this.intents
      .find({ groupId, status: 'active', expiresAt: { $gt: now } })
      .lean<Intent[]>()
      .exec();
    const authors = await this.loadAuthors(activeMemberIds(group));
    // Hidden from every viewer: an empty audience makes the fan-out send `removed` everywhere.
    if (hasHiddenMember(group, authors)) return { memberIntents, viewers: new Map() };
    const memberIds = activeMemberIds(group).map((id) => new Types.ObjectId(id));
    const excluded = await this.visibility.excludedByMembers(memberIds);

    const byViewer = new Map<string, { viewerIntent: Intent; sightings: MemberSighting[] }>();
    for (const intent of memberIntents) {
      const matches: ViewerMatch[] = await this.visibility.viewersOf(intent, now);
      for (const match of matches) {
        const viewerId = match.viewerIntent.userId.toHexString();
        if (
          excluded.userIds.has(viewerId) ||
          excluded.viewerIntentIds.has(match.viewerIntent._id.toHexString()) ||
          match.viewerIntent.groupId != null
        ) {
          continue;
        }
        const entry = byViewer.get(viewerId) ?? { viewerIntent: match.viewerIntent, sightings: [] };
        entry.sightings.push({ intent, distanceM: match.distanceM });
        byViewer.set(viewerId, entry);
      }
    }

    const summary = summariseGroup(group, nameMap(authors));
    const viewers = new Map<string, GroupViewer>();
    for (const [viewerId, { viewerIntent, sightings }] of byViewer) {
      const sighting = foldSightings(sightings);
      if (sighting === null) continue;
      viewers.set(viewerId, {
        viewerIntent,
        person: toNearbyGroupDto(
          summary,
          sighting.anchor,
          sighting.distanceM,
          viewerIntent.freeDeliveryGapInr,
        ),
      });
    }
    return { memberIntents, viewers };
  }

  private async loadRecruiting(ids: readonly Types.ObjectId[]): Promise<Map<string, Group>> {
    if (ids.length === 0) return new Map();
    const groups = await this.groups
      .find({ _id: { $in: ids } }, GROUP_PROJECTION)
      .lean<Group[]>()
      .exec();
    return new Map(groups.filter(isRecruiting).map((g) => [g._id.toHexString(), g]));
  }

  private async loadAuthors(hexIds: readonly string[]): Promise<Map<string, EntryAuthor>> {
    const ids = [...new Set(hexIds)].map((id) => new Types.ObjectId(id));
    if (ids.length === 0) return new Map();
    const authors = await this.users
      .find({ _id: { $in: ids } }, AUTHOR_PROJECTION)
      .lean<EntryAuthor[]>()
      .exec();
    return new Map(authors.map((a) => [a._id.toHexString(), a]));
  }
}

function nameMap(authors: ReadonlyMap<string, NearbyAuthor>): Map<string, string | undefined> {
  return new Map([...authors].map(([id, a]) => [id, a.name]));
}

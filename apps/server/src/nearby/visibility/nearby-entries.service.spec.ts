import { Types } from 'mongoose';
import type { Model } from 'mongoose';

import type { Group, GroupMemberDoc } from '../../groups/group.schema';
import type { Intent } from '../../intents/intent.schema';
import type { User } from '../../users/user.schema';
import type { NearbyAuthor } from '../nearby.mapper';
import { NearbyEntriesService } from './nearby-entries.service';
import type {
  NearbyVisibilityService,
  ViewerMatch,
  VisibleIntent,
} from './nearby-visibility.service';

const NOW = new Date('2026-12-17T10:00:00.000Z');

function intent(overrides: Partial<Intent> = {}): Intent {
  return {
    _id: new Types.ObjectId(),
    userId: new Types.ObjectId(),
    groupId: null,
    platform: 'blinkit',
    cartValueInr: 80,
    freeDeliveryGapInr: 119,
    radiusM: 200,
    location: { type: 'Point', coordinates: [77.4465, 28.6331] },
    landmark: null,
    status: 'active',
    renewCount: 0,
    expiresAt: new Date(NOW.getTime() + 1_800_000),
    createdAt: NOW,
    updatedAt: NOW,
    ...overrides,
  };
}

type Standing = Pick<User, 'status' | 'moderation'>;
const ACTIVE: Standing = {
  status: 'active',
  moderation: { openReportCount: 0, hiddenFromNearby: false },
};

function author(
  id: Types.ObjectId,
  name: string,
  standing: Standing = ACTIVE,
): NearbyAuthor & Standing {
  return {
    _id: id,
    name,
    avatar: { type: 'initial', value: 'blue' },
    stats: { ratingUp: 0, ratingDown: 0, ordersPooled: 0, feesSavedInr: 0 },
    ...standing,
  };
}

const HIDDEN: Standing = {
  status: 'active',
  moderation: { openReportCount: 2, hiddenFromNearby: true },
};
const SUSPENDED: Standing = { ...ACTIVE, status: 'suspended' };

function groupOf(
  members: { userId: Types.ObjectId; cartValueInr: number }[],
  extra: Partial<Group> = {},
) {
  return {
    _id: new Types.ObjectId(),
    status: 'host_needed',
    activeCount: members.length,
    members: members.map(
      (m) => ({ ...m, role: 'joiner', state: 'active' }) as unknown as GroupMemberDoc,
    ),
    hostId: null,
    freeDeliveryThresholdInr: 199,
    ...extra,
  } as unknown as Group;
}

const chain = <T>(value: T) => ({ lean: () => ({ exec: () => Promise.resolve(value) }) });

function setup(opts: {
  visible?: VisibleIntent[];
  excluded?: string[];
  groups?: Group[];
  authors?: NearbyAuthor[];
  memberIntents?: Intent[];
  viewersOf?: (i: Intent) => ViewerMatch[];
  excludedByMembers?: { userIds: Set<string>; viewerIntentIds: Set<string> };
}) {
  const visibility = {
    visibleTo: jest.fn().mockResolvedValue(opts.visible ?? []),
    excludedUserIdsFor: jest.fn().mockResolvedValue(new Set(opts.excluded ?? [])),
    viewersOf: jest.fn((i: Intent) => Promise.resolve(opts.viewersOf?.(i) ?? [])),
    excludedByMembers: jest
      .fn()
      .mockResolvedValue(
        opts.excludedByMembers ?? { userIds: new Set(), viewerIntentIds: new Set() },
      ),
  };
  const groups = { find: jest.fn(() => chain(opts.groups ?? [])) };
  const intents = { find: jest.fn(() => chain(opts.memberIntents ?? [])) };
  const users = { find: jest.fn(() => chain(opts.authors ?? [])) };
  const service = new NearbyEntriesService(
    visibility as unknown as NearbyVisibilityService,
    groups as unknown as Model<Group>,
    intents as unknown as Model<Intent>,
    users as unknown as Model<User>,
  );
  return { service, visibility, groups, users };
}

describe('NearbyEntriesService', () => {
  const viewer = intent({ cartValueInr: 80, freeDeliveryGapInr: 100 });

  describe('listFor', () => {
    it('returns nothing (and loads nothing) when no one is visible', async () => {
      const { service, groups, users } = setup({});
      await expect(service.listFor(viewer, NOW)).resolves.toEqual([]);
      expect(groups.find).not.toHaveBeenCalled();
      expect(users.find).not.toHaveBeenCalled();
    });

    it('folds group members into ONE group entry and sorts closesMyGap → closest → newest', async () => {
      const riya = new Types.ObjectId();
      const kunal = new Types.ObjectId();
      const g = groupOf([
        { userId: riya, cartValueInr: 60 },
        { userId: kunal, cartValueInr: 70 },
      ]);
      const near = intent({ cartValueInr: 40 }); // person, does not close my gap, 10 m
      const far = intent({ cartValueInr: 150 }); // person, closes my gap, 90 m
      const riyaIntent = intent({ userId: riya, groupId: g._id });
      const kunalIntent = intent({ userId: kunal, groupId: g._id });
      const { service } = setup({
        visible: [
          { intent: near, rawDistanceM: 9, distanceM: 10 },
          { intent: riyaIntent, rawDistanceM: 48, distanceM: 50 },
          { intent: kunalIntent, rawDistanceM: 29, distanceM: 30 },
          { intent: far, rawDistanceM: 88, distanceM: 90 },
        ],
        groups: [g],
        authors: [
          author(near.userId, 'Neha'),
          author(far.userId, 'Asha'),
          author(riya, 'Riya Sharma'),
          author(kunal, 'Kunal'),
        ],
      });

      const items = await service.listFor(viewer, NOW);

      expect(items.map((i) => i.kind)).toEqual(['group', 'person', 'person']);
      const [groupEntry, closer, other] = items;
      expect(groupEntry).toMatchObject({
        groupId: g._id.toHexString(),
        intentId: [riyaIntent, kunalIntent].map((i) => i._id.toHexString()).sort()[0],
        cartValueInr: 130,
        freeDeliveryGapInr: 69,
        closesMyGap: true,
        distanceM: 30,
        memberCount: 2,
        memberFirstNames: ['Riya', 'Kunal'],
        hasHost: false,
        user: null,
      });
      expect(closer?.intentId).toBe(far._id.toHexString());
      expect(closer?.closesMyGap).toBe(true);
      expect(other?.intentId).toBe(near._id.toHexString());
      expect(other?.closesMyGap).toBe(false);
    });

    it('hides a group when any active member is excluded, and never shows full groups', async () => {
      const blocked = new Types.ObjectId();
      const g1 = groupOf([
        { userId: new Types.ObjectId(), cartValueInr: 60 },
        { userId: blocked, cartValueInr: 60 },
      ]);
      const memberOfG1 = intent({ userId: g1.members[0]?.userId, groupId: g1._id });
      const fullGroupId = new Types.ObjectId();
      const memberOfFull = intent({ groupId: fullGroupId });
      const { service } = setup({
        visible: [
          { intent: memberOfG1, rawDistanceM: 10, distanceM: 10 },
          { intent: memberOfFull, rawDistanceM: 10, distanceM: 10 },
        ],
        excluded: [blocked.toHexString()],
        // The full group is filtered out by isRecruiting.
        groups: [g1, groupOf([], { _id: fullGroupId, activeCount: 4 })],
      });
      await expect(service.listFor(viewer, NOW)).resolves.toEqual([]);
    });

    it.each([
      ['moderation-hidden', HIDDEN],
      ['suspended', SUSPENDED],
    ])('hides the whole group when another member is %s', async (_label, standing) => {
      const ok = new Types.ObjectId();
      const bad = new Types.ObjectId();
      const g = groupOf([
        { userId: ok, cartValueInr: 60 },
        { userId: bad, cartValueInr: 60 },
      ]);
      const person = intent({ cartValueInr: 40 });
      const { service } = setup({
        visible: [
          { intent: intent({ userId: ok, groupId: g._id }), rawDistanceM: 10, distanceM: 10 },
          { intent: person, rawDistanceM: 20, distanceM: 20 },
        ],
        groups: [g],
        authors: [author(ok, 'Riya'), author(bad, 'Aman', standing), author(person.userId, 'Neha')],
      });
      const items = await service.listFor(viewer, NOW);
      expect(items.map((i) => i.kind)).toEqual(['person']);
    });

    it('hides a group whose member account is gone', async () => {
      const ok = new Types.ObjectId();
      const g = groupOf([
        { userId: ok, cartValueInr: 60 },
        { userId: new Types.ObjectId(), cartValueInr: 60 },
      ]);
      const { service } = setup({
        visible: [
          { intent: intent({ userId: ok, groupId: g._id }), rawDistanceM: 10, distanceM: 10 },
        ],
        groups: [g],
        authors: [author(ok, 'Riya')],
      });
      await expect(service.listFor(viewer, NOW)).resolves.toEqual([]);
    });

    it('clamps the group remaining gap at 0 when the combined cart passes the threshold', async () => {
      const a = new Types.ObjectId();
      const b = new Types.ObjectId();
      const g = groupOf(
        [
          { userId: a, cartValueInr: 150 },
          { userId: b, cartValueInr: 120 },
        ],
        { freeDeliveryThresholdInr: 199 },
      );
      const { service } = setup({
        visible: [
          { intent: intent({ userId: a, groupId: g._id }), rawDistanceM: 10, distanceM: 10 },
        ],
        groups: [g],
        authors: [author(a, 'Riya'), author(b, 'Aman')],
      });
      const [entry] = await service.listFor(viewer, NOW);
      expect(entry).toMatchObject({ kind: 'group', cartValueInr: 270, freeDeliveryGapInr: 0 });
    });

    it('drops a person whose author profile is missing', async () => {
      const { service } = setup({
        visible: [{ intent: intent(), rawDistanceM: 10, distanceM: 10 }],
      });
      await expect(service.listFor(viewer, NOW)).resolves.toEqual([]);
    });
  });

  describe('audienceOf', () => {
    it('returns null for a group that is gone or full', async () => {
      const { service } = setup({ groups: [] });
      await expect(service.audienceOf(new Types.ObjectId(), NOW)).resolves.toBeNull();
    });

    it('has no viewers (so everyone gets removed) when a member is moderation-hidden', async () => {
      const a = new Types.ObjectId();
      const b = new Types.ObjectId();
      const g = groupOf([
        { userId: a, cartValueInr: 100 },
        { userId: b, cartValueInr: 50 },
      ]);
      const aIntent = intent({ userId: a, groupId: g._id });
      const v1 = intent();
      const { service, visibility } = setup({
        groups: [g],
        memberIntents: [aIntent],
        authors: [author(a, 'Riya'), author(b, 'Aman', HIDDEN)],
        viewersOf: () => [{ viewerIntent: v1, rawDistanceM: 10, distanceM: 10 }],
      });

      const audience = await service.audienceOf(g._id, NOW);

      expect(audience?.memberIntents).toEqual([aIntent]);
      expect(audience?.viewers.size).toBe(0);
      expect(visibility.viewersOf).not.toHaveBeenCalled();
    });

    it('gives each outside viewer one entry with the closest member distance', async () => {
      const a = new Types.ObjectId();
      const b = new Types.ObjectId();
      const g = groupOf([
        { userId: a, cartValueInr: 100 },
        { userId: b, cartValueInr: 50 },
      ]);
      const aIntent = intent({ userId: a, groupId: g._id });
      const bIntent = intent({ userId: b, groupId: g._id });
      const v1 = intent({ freeDeliveryGapInr: 100 });
      const v2 = intent({ freeDeliveryGapInr: 200 });
      const blockedViewer = intent();
      const memberViewer = intent({ groupId: new Types.ObjectId() });
      const match = (v: Intent, d: number): ViewerMatch => ({
        viewerIntent: v,
        rawDistanceM: d,
        distanceM: d,
      });
      const { service } = setup({
        groups: [g],
        memberIntents: [aIntent, bIntent],
        authors: [author(a, 'Riya'), author(b, 'Aman')],
        excludedByMembers: {
          userIds: new Set([blockedViewer.userId.toHexString()]),
          viewerIntentIds: new Set(),
        },
        viewersOf: (i) =>
          i === aIntent
            ? [match(v1, 80), match(blockedViewer, 10), match(memberViewer, 10)]
            : [match(v1, 40), match(v2, 60)],
      });

      const audience = await service.audienceOf(g._id, NOW);

      expect(audience?.memberIntents).toHaveLength(2);
      expect([...(audience?.viewers.keys() ?? [])].sort()).toEqual(
        [v1.userId.toHexString(), v2.userId.toHexString()].sort(),
      );
      const forV1 = audience?.viewers.get(v1.userId.toHexString())?.person;
      expect(forV1).toMatchObject({ kind: 'group', distanceM: 40, cartValueInr: 150 });
      expect(forV1?.closesMyGap).toBe(true);
      expect(audience?.viewers.get(v2.userId.toHexString())?.person.closesMyGap).toBe(false);
    });
  });
});

import type { INestApplication } from '@nestjs/common';
import { type Model, Types } from 'mongoose';

import { MESSAGE_MODEL, type Message } from '../src/messages/message.schema';
import { BLOCK_MODEL, type Block } from '../src/nearby/visibility/block.schema';
import { ORDER_HISTORY_MODEL, type OrderHistory } from '../src/orders/order-history.schema';
import { REQUEST_MODEL, type Request } from '../src/requests/request.schema';
import { BlocksService } from '../src/safety/blocks.service';
import { REPORT_MODEL, type Report } from '../src/safety/report.schema';
import { ReportsService } from '../src/safety/reports.service';
import { SAFETY_RETENTION_MS } from '../src/safety/safety.constants';
import { USER_MODEL, type User } from '../src/users/user.schema';
import { FakeIdentityVerifier } from './support/fake-identity-verifier';
import { People, type Person } from './support/people';
import { createTestApp } from './support/test-app';

const DAY_MS = 24 * 60 * 60_000;

describe('/v1/blocks and /v1/reports (e2e)', () => {
  const identity = new FakeIdentityVerifier();
  let app: INestApplication;
  let people: People;
  let users: Model<User>;
  let blocks: Model<Block>;
  let reports: Model<Report>;
  let requests: Model<Request>;

  beforeAll(async () => {
    app = await createTestApp(identity);
    people = new People(app, identity, 'safety');
    users = people.model<User>(USER_MODEL);
    blocks = people.model<Block>(BLOCK_MODEL);
    reports = people.model<Report>(REPORT_MODEL);
    requests = people.model<Request>(REQUEST_MODEL);
    await Promise.all([blocks.syncIndexes(), reports.syncIndexes()]);
  });

  afterAll(async () => {
    await app.close();
  });

  function seenBy(viewer: Person): Promise<string[]> {
    return people
      .call('get', '/nearby', viewer)
      .expect(200)
      .then((res) =>
        (res.body as { items: { user: { id: string } | null }[] }).items.flatMap((item) =>
          item.user === null ? [] : [item.user.id],
        ),
      );
  }

  function report(from: Person, target: Person, extra: object = {}) {
    return people
      .call('post', '/reports', from)
      .send({ targetUserId: target.userId, reason: 'no_show', ...extra });
  }

  /** An old finished order together, so a report from `a` about `b` counts for auto-hide. */
  async function orderedTogether(a: Person, b: Person, daysAgo: number): Promise<void> {
    const groupRef = new Types.ObjectId().toHexString();
    const row: Omit<OrderHistory, '_id' | 'userId'> = {
      groupRef,
      closedAt: new Date(Date.now() - daysAgo * DAY_MS),
      platform: 'blinkit',
      origin: 'match',
      groupSize: 2,
      role: 'joiner',
      cartValueInr: 40,
      shareInr: 40,
      feeSavedInr: 25,
      coMembers: [],
    };
    await people.model<OrderHistory>(ORDER_HISTORY_MODEL).create([
      { ...row, userId: new Types.ObjectId(a.userId) },
      { ...row, userId: new Types.ObjectId(b.userId) },
    ]);
  }

  describe('blocks', () => {
    it('hides both people from each other, cancels the pending request and lists the block', async () => {
      const a = await people.create('Asha');
      const b = await people.create('Bela');
      const sent = await people.sendRequest(a, b);

      await people.call('post', '/blocks', b).send({ userId: a.userId }).expect(204);
      await people.call('post', '/blocks', b).send({ userId: a.userId }).expect(204);

      const stored = await requests.findById(sent.id).lean<Request>().exec();
      expect(stored).toMatchObject({ status: 'cancelled', cancelReason: 'blocked' });
      expect(await seenBy(a)).not.toContain(b.userId);
      expect(await seenBy(b)).not.toContain(a.userId);
      const list = await people.call('get', '/blocks', b).expect(200);
      expect(list.body).toEqual({
        items: [
          expect.objectContaining({
            user: expect.objectContaining({ id: a.userId, name: 'Asha' }) as object,
          }),
        ],
      });
      // The blocked person is never told.
      const other = await people.call('get', '/blocks', a).expect(200);
      expect(other.body).toEqual({ items: [] });
    });

    it('lets them see each other again after an unblock, which is idempotent', async () => {
      const a = await people.create('Asha');
      const b = await people.create('Bela');
      await people.postIntent(a);
      await people.postIntent(b);
      await people.call('post', '/blocks', a).send({ userId: b.userId }).expect(204);

      await people.call('delete', `/blocks/${b.userId}`, a).expect(204);
      await people.call('delete', `/blocks/${b.userId}`, a).expect(204);

      expect(await seenBy(a)).toContain(b.userId);
    });

    it('rejects blocking yourself, an unknown user and a malformed id', async () => {
      const a = await people.create('Asha');
      const self = await people.call('post', '/blocks', a).send({ userId: a.userId }).expect(400);
      expect(self.body).toMatchObject({ error: { code: 'CANNOT_BLOCK_SELF' } });
      const unknown = new Types.ObjectId().toHexString();
      await people.call('post', '/blocks', a).send({ userId: unknown }).expect(404);
      await people.call('post', '/blocks', a).send({ userId: 'nope' }).expect(400);
      await people.call('delete', '/blocks/nope', a).expect(400);
    });

    it('keeps the block without an end date while a report is open, then for a year', async () => {
      const a = await people.create('Asha');
      const b = await people.create('Bela');
      await report(a, b, { alsoBlock: true }).expect(201);
      const pair = { userId: a.userId, blockedUserId: b.userId };
      const open = await blocks.findOne(pair).lean<Block>().exec();
      expect(open?.expiresAt).toBeUndefined();

      const filed = await reports.findOne({ reporterId: a.userId }).lean<Report>().exec();
      await app
        .get(ReportsService)
        .resolve(
          filed?._id ?? new Types.ObjectId(),
          { status: 'dismissed', action: 'none' },
          new Types.ObjectId(),
        );

      const closed = await blocks.findOne(pair).lean<Block>().exec();
      expect(closed?.expiresAt?.getTime()).toBe(
        (closed?.createdAt.getTime() ?? 0) + SAFETY_RETENTION_MS,
      );
      await expect(
        app.get(BlocksService).syncExpiry(new Types.ObjectId(), new Types.ObjectId()),
      ).resolves.toBeUndefined();
    });
  });

  describe('reports', () => {
    it('stores the last chat messages as evidence when both share the group', async () => {
      const a = await people.create('Asha');
      const b = await people.create('Bela');
      const groupId = await people.formGroup(a, b);
      const messages = people.model<Message>(MESSAGE_MODEL);
      await messages.create(
        Array.from({ length: 55 }, (_, n) => ({
          groupId,
          senderId: b.userId,
          clientMessageId: `m-${n}`,
          type: 'text',
          body: `message ${n}`,
        })),
        { ordered: true },
      );

      const res = await report(a, b, { groupId, details: '  rude  ' }).expect(201);

      expect(res.body).toMatchObject({ status: 'open' });
      const stored = await reports.findOne({ reporterId: a.userId }).lean<Report>().exec();
      expect(stored?.groupId?.toHexString()).toBe(groupId);
      expect(stored?.details).toBe('rude');
      expect(stored?.qualifies).toBe(true);
      const bodies = stored?.evidence?.messages.map((m) => m.body) ?? [];
      expect(bodies).toHaveLength(50);
      expect([bodies[0], bodies[49]]).toEqual(['message 5', 'message 54']);
    });

    it('files the report without evidence when the caller is not in that group', async () => {
      const a = await people.create('Asha');
      const b = await people.create('Bela');
      const outsider = await people.create('Omar');
      const groupId = await people.formGroup(a, b);

      await report(outsider, b, { groupId }).expect(201);

      const stored = await reports.findOne({ reporterId: outsider.userId }).lean<Report>().exec();
      expect(stored?.groupId).toBeUndefined();
      expect(stored?.evidence).toBeUndefined();
      expect(stored?.qualifies).toBe(false);
    });

    it('accepts null for the optional fields, as the app sends them', async () => {
      const a = await people.create('Asha');
      const b = await people.create('Bela');
      await report(a, b, { groupId: null, details: null }).expect(201);

      const stored = await reports.findOne({ reporterId: a.userId }).lean<Report>().exec();
      expect(stored?.reason).toBeDefined();
      expect(stored?.groupId).toBeUndefined();
      expect(stored?.details).toBeUndefined();
    });

    it('allows one open report per person, and still blocks when asked again', async () => {
      const a = await people.create('Asha');
      const b = await people.create('Bela');
      await report(a, b).expect(201);

      const again = await report(a, b, { alsoBlock: true }).expect(409);

      expect(again.body).toMatchObject({ error: { code: 'REPORT_ALREADY_OPEN' } });
      expect(await blocks.countDocuments({ userId: a.userId })).toBe(1);
      const self = await report(a, a).expect(400);
      expect(self.body).toMatchObject({ error: { code: 'CANNOT_REPORT_SELF' } });
      await report(a, b, { reason: 'wrong_item' }).expect(400);
    });

    it('hides someone after three qualifying reports and shows them again below three', async () => {
      const target = await people.create('Tara');
      const viewer = await people.create('Vik');
      await people.postIntent(target);
      await people.postIntent(viewer);
      const reporters = [
        await people.create('R1'),
        await people.create('R2'),
        await people.create('R3'),
      ];
      const stranger = await people.create('Stranger');
      const longAgo = await people.create('LongAgo');
      await orderedTogether(longAgo, target, 40);
      for (const reporter of reporters) await orderedTogether(reporter, target, 5);

      await report(stranger, target).expect(201);
      await report(longAgo, target).expect(201);
      for (const reporter of reporters.slice(0, 2)) await report(reporter, target).expect(201);
      expect(await seenBy(viewer)).toContain(target.userId);

      const [, , third] = reporters;
      if (third === undefined) throw new Error('third reporter missing');
      await report(third, target).expect(201);

      expect(await seenBy(viewer)).not.toContain(target.userId);
      const hidden = await users.findById(target.userId).lean<User>().exec();
      expect(hidden?.moderation).toEqual({ openReportCount: 3, hiddenFromNearby: true });

      const filed = await reports.findOne({ reporterId: third.userId }).lean<Report>().exec();
      await app
        .get(ReportsService)
        .resolve(
          filed?._id ?? new Types.ObjectId(),
          { status: 'dismissed', action: 'none' },
          new Types.ObjectId(),
        );
      expect(await seenBy(viewer)).toContain(target.userId);
    });

    it('counts a report on the second try when the first one stopped halfway', async () => {
      const a = await people.create('Asha');
      const target = await people.create('Tara');
      await orderedTogether(a, target, 5);
      await report(a, target).expect(201);
      const uncounted = { moderation: { openReportCount: 0, hiddenFromNearby: false } };
      await users.updateOne({ _id: target.userId }, { $set: uncounted }).exec();

      await report(a, target).expect(409);

      const counted = await users.findById(target.userId).lean<User>().exec();
      expect(counted?.moderation.openReportCount).toBe(1);
    });

    it('drops an open report after a year, and lets the block expire again', async () => {
      const a = await people.create('Asha');
      const target = await people.create('Tara');
      await orderedTogether(a, target, 5);
      await report(a, target, { alsoBlock: true }).expect(201);
      const service = app.get(ReportsService);

      await service.dropOldOpenReports(new Date(Date.now() + SAFETY_RETENTION_MS - DAY_MS));
      expect(await reports.countDocuments({ reporterId: a.userId })).toBe(1);
      await service.dropOldOpenReports(new Date(Date.now() + SAFETY_RETENTION_MS + DAY_MS));

      expect(await reports.countDocuments({ reporterId: a.userId })).toBe(0);
      const block = await blocks.findOne({ userId: a.userId }).lean<Block>().exec();
      expect(block?.expiresAt).toBeInstanceOf(Date);
      const after = await users.findById(target.userId).lean<User>().exec();
      expect(after?.moderation.openReportCount).toBe(0);
    });

    it('drops evidence 30 days after the decision, not before', async () => {
      const a = await people.create('Asha');
      const b = await people.create('Bela');
      const groupId = await people.formGroup(a, b);
      await report(a, b, { groupId }).expect(201);
      const service = app.get(ReportsService);
      const filed = await reports.findOne({ reporterId: a.userId }).lean<Report>().exec();
      const id = filed?._id ?? new Types.ObjectId();
      await service.resolve(id, { status: 'actioned', action: 'warned' }, new Types.ObjectId());

      await service.dropOldEvidence(new Date(Date.now() + 29 * DAY_MS));
      expect((await reports.findById(id).lean<Report>().exec())?.evidence).toBeDefined();
      await service.dropOldEvidence(new Date(Date.now() + 31 * DAY_MS));
      expect((await reports.findById(id).lean<Report>().exec())?.evidence).toBeUndefined();
    });
  });
});

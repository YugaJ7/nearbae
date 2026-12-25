import type { INestApplication } from '@nestjs/common';
import { type Model, Types } from 'mongoose';
import request from 'supertest';
import type { App } from 'supertest/types';

import { AccountSweeper } from '../src/account/account-sweeper';
import { ADMIN_UIDS } from '../src/admin/admin.guard';
import { AdminSafetyModule } from '../src/admin/admin-safety.module';
import { DEVICE_MODEL, type Device } from '../src/devices/device.schema';
import { GROUP_MODEL, type Group } from '../src/groups/group.schema';
import { INTENT_MODEL, type Intent } from '../src/intents/intent.schema';
import { ORDER_HISTORY_MODEL, type OrderHistory } from '../src/orders/order-history.schema';
import { RATING_PROMPT_MODEL, type RatingPrompt } from '../src/ratings/rating-prompt.schema';
import { REPORT_MODEL, type Report } from '../src/safety/report.schema';
import { REQUEST_MODEL, type Request } from '../src/requests/request.schema';
import {
  ACCOUNT_TOMBSTONE_MODEL,
  type AccountTombstone,
} from '../src/users/account-tombstone.schema';
import { USER_MODEL, type User } from '../src/users/user.schema';
import { FAKE_APP_CHECK_TOKEN, FakeIdentityVerifier } from './support/fake-identity-verifier';
import { People, type Person } from './support/people';
import { createTestApp } from './support/test-app';

const DAY_MS = 24 * 60 * 60_000;
const ADMIN_UID = 'account-admin';

describe('account deletion, suspension and the admin queue (e2e)', () => {
  const identity = new FakeIdentityVerifier();
  let app: INestApplication;
  let people: People;
  let users: Model<User>;
  let groups: Model<Group>;
  let admin: Pick<Person, 'token'>;

  beforeAll(async () => {
    app = await createTestApp(identity);
    people = new People(app, identity, 'account');
    users = people.model<User>(USER_MODEL);
    groups = people.model<Group>(GROUP_MODEL);
    const uids: string[] = app.select(AdminSafetyModule).get(ADMIN_UIDS);
    uids.push(ADMIN_UID);
    admin = { token: identity.idToken(ADMIN_UID, { admin: true }) };
    await people.call('post', '/auth/session', admin).expect(201);
  });

  afterEach(() => {
    identity.accountsDown = false;
  });

  afterAll(async () => {
    await app.close();
  });

  function stored(person: Person): Promise<User | null> {
    return users.findById(person.userId).lean<User>().exec();
  }

  function sweepAt(days: number): Promise<void> {
    return app.get(AccountSweeper).sweep(new Date(Date.now() + days * DAY_MS));
  }

  /** The group as it is after the host placed the order. */
  async function markOrdered(groupId: string, host: Person): Promise<void> {
    await groups
      .updateOne(
        { _id: groupId },
        {
          $set: {
            status: 'ordered',
            hostId: new Types.ObjectId(host.userId),
            hostUpiId: 'host@oksbi',
            hostNeededSince: null,
            orderPlacedAt: new Date(),
          },
        },
      )
      .exec();
  }

  describe('DELETE /v1/me', () => {
    it('erases personal data, ends live activity and frees the email', async () => {
      const a = await people.create('Asha');
      const b = await people.create('Bela');
      const sent = await people.sendRequest(a, b);
      await people.call('patch', '/me', a).send({ upiId: 'asha@okicici' }).expect(200);
      await people.model<Device>(DEVICE_MODEL).create({
        userId: a.userId,
        token: `token-${a.uid}`,
        platform: 'android',
        appVersion: '1.0.0',
        lastSeenAt: new Date(),
      });

      await people.call('delete', '/me', a).expect(204);

      const user = await stored(a);
      expect(user).toMatchObject({ status: 'deleted', emailDomain: 'deleted' });
      for (const field of ['name', 'email', 'firebaseUid', 'gender', 'upiId']) {
        expect(user).not.toHaveProperty(field);
      }
      expect(identity.deletedUids.has(a.uid)).toBe(true);
      expect(await people.model<Device>(DEVICE_MODEL).countDocuments({ userId: a.userId })).toBe(0);
      const intent = await people
        .model<Intent>(INTENT_MODEL)
        .findOne({ userId: a.userId })
        .lean<Intent>()
        .exec();
      expect(intent?.status).toBe('cancelled');
      expect(intent?.location).toBeUndefined();
      const cancelled = await people
        .model<Request>(REQUEST_MODEL)
        .findById(sent.id)
        .lean<Request>();
      expect(cancelled).toMatchObject({ status: 'cancelled', cancelReason: 'account_closed' });

      await people.call('delete', '/me', a).expect(401);
      const again = { token: identity.idToken('account-again', { email: a.email }) };
      const session = await people.call('post', '/auth/session', again).expect(201);
      expect(session.body).toMatchObject({ isNewUser: true });
    });

    it('still works below the minimum app version', async () => {
      const a = await people.create('Asha');
      await people.call('delete', '/me', a).set('X-App-Version', '0.0.0').expect(204);
    });

    it('leaves an open group', async () => {
      const a = await people.create('Asha');
      const b = await people.create('Bela');
      const groupId = await people.formGroup(a, b);

      await people.call('delete', '/me', a).expect(204);

      expect(await groups.findById(groupId).exec()).toBeNull();
      expect((await stored(b))?.activeGroupId).toBeNull();
      expect((await stored(a))?.activeGroupId).toBeNull();
    });

    it('stays as "Deleted user" in an ordered group, which the others can still close', async () => {
      const host = await people.create('Hari');
      const b = await people.create('Bela');
      const groupId = await people.formGroup(b, host);
      await markOrdered(groupId, host);

      await people.call('delete', '/me', host).expect(204);

      const seen = await people.call('get', `/groups/${groupId}`, b).expect(200);
      const body = seen.body as {
        hostUpiId: string | null;
        members: { user: { id: string; name: string }; receivedAt: string | null }[];
      };
      const deleted = body.members.find((member) => member.user.id === host.userId);
      expect(deleted?.user.name).toBe('Deleted user');
      expect(deleted?.receivedAt).not.toBeNull();
      expect(body.hostUpiId).toBeNull();

      await people.call('post', `/groups/${groupId}/received`, b).expect(200);

      expect(await groups.findById(groupId).exec()).toBeNull();
      const history = people.model<OrderHistory>(ORDER_HISTORY_MODEL);
      const rows = await history.find({ groupRef: groupId }).lean<OrderHistory[]>().exec();
      expect(rows.map((row) => row.userId.toHexString())).toEqual([b.userId]);
      expect(rows[0]?.coMembers).toEqual(['Deleted user']);
      const prompts = people.model<RatingPrompt>(RATING_PROMPT_MODEL);
      expect(await prompts.countDocuments({ orderRef: groupId })).toBe(0);
    });

    it("replaces the first name in other people's order history, also after a rename", async () => {
      const a = await people.create('Asha Rao');
      const b = await people.create('Bela');
      const groupId = await people.formGroup(a, b);
      await markOrdered(groupId, b);
      await people.call('post', `/groups/${groupId}/received`, a).expect(200);
      await people.call('post', `/groups/${groupId}/received`, b).expect(200);
      await people.call('patch', '/me', a).send({ name: 'Ash' }).expect(200);

      await people.call('delete', '/me', a).expect(204);

      const row = await people
        .model<OrderHistory>(ORDER_HISTORY_MODEL)
        .findOne({ groupRef: groupId, userId: b.userId })
        .lean<OrderHistory>()
        .exec();
      expect(row?.coMembers).toEqual(['Deleted user']);
    });

    it('stops counting the reports it filed, so signing up again cannot hide someone', async () => {
      const target = await people.create('Tara');
      const targetIntent = await people.postIntent(target);
      let lastReporter = '';
      for (let round = 0; round < 3; round += 1) {
        const again = await people.create(`Round${round}`);
        await people.postIntent(again);
        await people
          .call('post', '/requests', again)
          .send({ toIntentId: targetIntent.id })
          .expect(201);
        await people
          .call('post', '/reports', again)
          .send({ targetUserId: target.userId, reason: 'spam' })
          .expect(201);
        lastReporter = again.userId;
        expect((await stored(target))?.moderation.openReportCount).toBe(1);
        await people.call('delete', '/me', again).expect(204);
      }

      expect((await stored(target))?.moderation).toEqual({
        openReportCount: 0,
        hiddenFromNearby: false,
      });
      // The admin still sees them until the purge.
      const reports = people.model<Report>(REPORT_MODEL);
      expect(await reports.countDocuments({ targetUserId: target.userId, status: 'open' })).toBe(3);
      expect(await reports.countDocuments({ reporterId: lastReporter })).toBe(1);
    });

    it('finishes the Firebase part later when Firebase is down', async () => {
      const a = await people.create('Asha');
      identity.accountsDown = true;

      await people.call('delete', '/me', a).expect(204);

      expect((await stored(a))?.firebaseUid).toBe(a.uid);
      const refused = await people.call('post', '/auth/session', a).expect(403);
      expect(refused.body).toMatchObject({ error: { code: 'ACCOUNT_DELETED' } });

      identity.accountsDown = false;
      await sweepAt(0);
      expect(identity.deletedUids.has(a.uid)).toBe(true);
      expect(await stored(a)).not.toHaveProperty('firebaseUid');
    });

    it('purges the rest before 7 days, but keeps an open report about the person', async () => {
      const a = await people.create('Asha');
      const b = await people.create('Bela');
      await people.call('post', '/blocks', a).send({ userId: b.userId }).expect(204);
      await people
        .call('post', '/reports', a)
        .send({ targetUserId: b.userId, reason: 'spam' })
        .expect(201);
      await people
        .call('post', '/reports', b)
        .send({ targetUserId: a.userId, reason: 'spam' })
        .expect(201);
      await people.call('delete', '/me', a).expect(204);

      await sweepAt(5);
      expect(await stored(a)).not.toBeNull();
      await sweepAt(6.1);

      expect(await stored(a)).toBeNull();
      expect((await people.call('get', '/blocks', a).expect(401)).status).toBe(401);
      const reports = people.model<Report>(REPORT_MODEL);
      expect(await reports.countDocuments({ reporterId: a.userId })).toBe(0);
      const about = await reports.findOne({ targetUserId: a.userId }).lean<Report>().exec();
      expect(about).not.toBeNull();

      await people
        .call('patch', `/admin/reports/${about?._id.toHexString() ?? ''}`, admin)
        .send({ status: 'dismissed', action: 'none' })
        .expect(200);
      expect(await reports.countDocuments({ targetUserId: a.userId })).toBe(0);
    });
  });

  describe('admin', () => {
    it('refuses everyone who is not a listed admin with the claim', async () => {
      const a = await people.create('Asha');
      const claimOnly = { token: identity.idToken('someone-else', { admin: true }) };
      const listedOnly = { token: identity.idToken(ADMIN_UID) };
      for (const who of [a, claimOnly, listedOnly]) {
        await people.call('get', '/admin/reports', who).expect(403);
        await people
          .call('post', `/admin/users/${a.userId}/suspend`, who)
          .send({ reason: 'because' })
          .expect(403);
        await people.call('post', `/admin/users/${a.userId}/reinstate`, who).expect(403);
        await people.call('post', '/admin/users/delete', who).send({ email: a.email }).expect(403);
      }
      expect((await stored(a))?.status).toBe('active');
    });

    it('pages through the queue and records a decision', async () => {
      const target = await people.create('Tara');
      for (const name of ['One', 'Two', 'Three']) {
        const reporter = await people.create(name);
        await people
          .call('post', '/reports', reporter)
          .send({ targetUserId: target.userId, reason: 'spam', details: `from ${name}` })
          .expect(201);
      }

      const first = await people
        .call('get', '/admin/reports?status=open&limit=2', admin)
        .expect(200);
      const page = first.body as { items: { id: string; details: string }[]; nextBefore: string };
      expect(page.items.map((item) => item.details)).toEqual(['from Three', 'from Two']);
      expect(page.items[0]).toMatchObject({ targetOpenReportCount: 3, evidence: null });
      const second = await people
        .call('get', `/admin/reports?status=open&limit=2&before=${page.nextBefore}`, admin)
        .expect(200);
      expect((second.body as { items: { details: string }[] }).items[0]?.details).toBe('from One');

      const resolved = await people
        .call('patch', `/admin/reports/${page.items[0]?.id ?? ''}`, admin)
        .send({ status: 'actioned', action: 'warned', note: ' First warning ' })
        .expect(200);
      expect(resolved.body).toMatchObject({
        status: 'actioned',
        resolution: { action: 'warned', note: 'First warning' },
        targetOpenReportCount: 2,
      });
      expect((await stored(target))?.status).toBe('active');
      const missing = new Types.ObjectId().toHexString();
      await people
        .call('patch', `/admin/reports/${missing}`, admin)
        .send({ status: 'dismissed', action: 'none' })
        .expect(404);
    });

    it('suspends at once, and reinstates', async () => {
      const a = await people.create('Asha');
      const b = await people.create('Bela');
      const groupId = await people.formGroup(a, b);

      await people
        .call('post', `/admin/users/${a.userId}/suspend`, admin)
        .send({ reason: 'Payment fraud' })
        .expect(204);

      const refused = await people.call('get', '/me', a).expect(403);
      expect(refused.body).toMatchObject({ error: { code: 'ACCOUNT_SUSPENDED' } });
      expect(await groups.findById(groupId).exec()).toBeNull();
      await people.call('patch', '/me', a).send({ name: 'New' }).expect(403);
      await people.call('post', '/auth/session', a).expect(403);

      await people.call('post', `/admin/users/${a.userId}/reinstate`, admin).expect(204);
      await people.call('get', '/me', a).expect(200);
      const twice = await people
        .call('post', `/admin/users/${a.userId}/reinstate`, admin)
        .expect(409);
      expect(twice.body).toMatchObject({ error: { code: 'USER_NOT_SUSPENDED' } });
    });

    it('a suspended host of an ordered group does not hold it up, and can come back', async () => {
      const host = await people.create('Hari');
      const b = await people.create('Bela');
      const groupId = await people.formGroup(b, host);
      await markOrdered(groupId, host);

      await people
        .call('post', `/admin/users/${host.userId}/suspend`, admin)
        .send({ reason: 'Payment fraud' })
        .expect(204);

      const group = await groups.findById(groupId).lean<Group>().exec();
      const member = group?.members.find((m) => m.userId.toHexString() === host.userId);
      expect(member?.receivedAt).toBeInstanceOf(Date);
      expect(group?.hostUpiId).toBeNull();
      await people.call('post', `/groups/${groupId}/received`, b).expect(200);
      expect(await groups.findById(groupId).exec()).toBeNull();
      await people.call('post', `/admin/users/${host.userId}/reinstate`, admin).expect(204);
      expect(await stored(host)).toMatchObject({ status: 'active', activeGroupId: null });
    });

    it('the sweeper takes a suspended person out of a group when the first try failed', async () => {
      const a = await people.create('Asha');
      const b = await people.create('Bela');
      const groupId = await people.formGroup(a, b);
      await users.updateOne({ _id: a.userId }, { $set: { status: 'suspended' } }).exec();

      await sweepAt(0);

      expect(await groups.findById(groupId).exec()).toBeNull();
      expect((await stored(a))?.activeGroupId).toBeNull();
    });

    it('a suspended user can delete the account but not sign up again', async () => {
      const a = await people.create('Asha');
      await people
        .call('post', `/admin/users/${a.userId}/suspend`, admin)
        .send({ reason: 'Payment fraud' })
        .expect(204);

      // With the session the phone already has: the suspended screen offers this.
      await people.call('delete', '/me', a).expect(204);

      const tombstones = people.model<AccountTombstone>(ACCOUNT_TOMBSTONE_MODEL);
      const left = await tombstones.findOne({ firebaseUid: a.uid }).lean<AccountTombstone>().exec();
      expect(left?.emailHash).toMatch(/^[a-f0-9]{64}$/);
      const fresh = {
        token: identity.idToken('account-evader', { email: a.email.toUpperCase() }),
      };
      const refused = await people.call('post', '/auth/session', fresh).expect(403);
      expect(refused.body).toMatchObject({ error: { code: 'ACCOUNT_SUSPENDED' } });
    });

    describe('someone hidden by reports who deletes the account (ADR 0037)', () => {
      /** Three people who met the person report them; returns the report ids. */
      async function hide(target: Person): Promise<string[]> {
        return (await reportedBy(target, ['Bela', 'Chitra', 'Divya'])).map(({ id }) => id);
      }

      async function reportedBy(
        target: Person,
        names: readonly string[],
      ): Promise<{ id: string; reporter: Person }[]> {
        const filedBy: { id: string; reporter: Person }[] = [];
        for (const name of names) {
          const reporter = await people.create(name);
          await people.orderedTogether(reporter, target, 5);
          const filed = await people
            .call('post', '/reports', reporter)
            .send({ targetUserId: target.userId, reason: 'harassment', alsoBlock: false })
            .expect(201);
          filedBy.push({ id: (filed.body as { id: string }).id, reporter });
        }
        expect((await stored(target))?.moderation.hiddenFromNearby).toBe(true);
        return filedBy;
      }

      async function signUpAgain(person: Person, status: 201 | 403): Promise<void> {
        const token = identity.idToken(`${person.uid}-again`, { email: person.email });
        await people.call('post', '/auth/session', { token }).expect(status);
      }

      function decide(reportId: string | undefined, status: string, action: string) {
        return people
          .call('patch', `/admin/reports/${String(reportId)}`, admin)
          .send({ status, action })
          .expect(200);
      }

      it('cannot sign up again until an admin dismisses the reports', async () => {
        const a = await people.create('Asha');
        const reports = await hide(a);
        await people.call('delete', '/me', a).expect(204);
        await signUpAgain(a, 403);

        await sweepAt(7); // The purge keeps the reports, and with them the bar.
        await signUpAgain(a, 403);

        await decide(reports[0], 'dismissed', 'none');
        await signUpAgain(a, 201);
      });

      it('stays out for the full year once an admin upholds a report', async () => {
        const a = await people.create('Asha');
        const reports = await hide(a);
        await people.call('delete', '/me', a).expect(204);

        await decide(reports[0], 'actioned', 'deleted');
        await decide(reports[1], 'dismissed', 'none');
        await decide(reports[2], 'dismissed', 'none');

        await signUpAgain(a, 403);
      });

      it('is out again when an admin dismisses one report and then upholds another', async () => {
        const a = await people.create('Asha');
        const reports = await hide(a);
        await people.call('delete', '/me', a).expect(204);

        await decide(reports[0], 'dismissed', 'none');
        await decide(reports[1], 'actioned', 'deleted');

        await signUpAgain(a, 403);
      });

      it('stays out when the last two reports are decided at the same moment', async () => {
        const a = await people.create('Asha');
        const reports = await hide(a);
        await people.call('delete', '/me', a).expect(204);
        await decide(reports[0], 'dismissed', 'none');

        await Promise.all([
          decide(reports[1], 'dismissed', 'none'),
          decide(reports[2], 'actioned', 'deleted'),
        ]);

        await signUpAgain(a, 403);
      });

      it('leaves nothing behind once every report is dismissed', async () => {
        const a = await people.create('Asha');
        const reports = await hide(a);
        await people.call('delete', '/me', a).expect(204);

        for (const report of reports) await decide(report, 'dismissed', 'none');

        const tombstones = people.model<AccountTombstone>(ACCOUNT_TOMBSTONE_MODEL);
        expect(await tombstones.countDocuments({ firebaseUid: a.uid }).exec()).toBe(0);
      });

      it('stays out when an admin upheld a report before the account was deleted', async () => {
        const a = await people.create('Asha');
        const reports = await hide(a);
        await decide(reports[0], 'actioned', 'deleted');
        await people
          .call('post', '/admin/users/delete', admin)
          .send({ email: a.email })
          .expect(204);

        await decide(reports[1], 'dismissed', 'none');
        await signUpAgain(a, 403);
      });

      it('stays out when the people who reported leave', async () => {
        const a = await people.create('Asha');
        const reporters = await reportedBy(a, ['Bela', 'Chitra', 'Divya']);
        await people.call('delete', '/me', a).expect(204);

        for (const { reporter } of reporters) {
          await people.call('delete', '/me', reporter).expect(204);
        }

        await signUpAgain(a, 403);
      });

      it('may sign up again when a report only led to a warning, or the admin takes it back', async () => {
        const a = await people.create('Asha');
        const reports = await hide(a);
        await people.call('delete', '/me', a).expect(204);

        await decide(reports[0], 'actioned', 'suspended');
        await signUpAgain(a, 403);
        await decide(reports[0], 'actioned', 'warned');
        await signUpAgain(a, 201);
      });

      it('forgets a report upheld before the person was reinstated', async () => {
        const a = await people.create('Asha');
        const reports = await hide(a);
        await decide(reports[0], 'actioned', 'suspended');
        await people
          .call('post', `/admin/users/${a.userId}/suspend`, admin)
          .send({ reason: 'harassment' })
          .expect(204);
        await people.call('post', `/admin/users/${a.userId}/reinstate`, admin).expect(204);

        await people.call('delete', '/me', a).expect(204);
        await signUpAgain(a, 201);
      });
    });

    it('deletes by email in any letter case, 404 when nobody has it', async () => {
      const a = await people.create('Asha');
      await people
        .call('post', '/admin/users/delete', admin)
        .send({ email: a.email.toUpperCase() })
        .expect(204);
      expect((await stored(a))?.status).toBe('deleted');
      await people.call('post', '/admin/users/delete', admin).send({ email: a.email }).expect(404);
    });
  });

  it('needs a session: 401 without a token', async () => {
    await request(app.getHttpServer() as App)
      .delete('/v1/me')
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN)
      .expect(401);
  });
});

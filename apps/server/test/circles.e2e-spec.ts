import { type INestApplication } from '@nestjs/common';
import { getModelToken } from '@nestjs/mongoose';
import { Test } from '@nestjs/testing';
import type { Model } from 'mongoose';
import request from 'supertest';
import type { App } from 'supertest/types';

import { AppModule } from '../src/app.module';
import { CIRCLE_MODEL, type Circle } from '../src/circles/circle.schema';
import type {
  CircleDetailDto,
  CircleDetailListResponseDto,
  CircleDto,
  CircleListResponseDto,
  InviteLinkDto,
  JoinByEmailResponseDto,
} from '../src/circles/circles.dto';
import { MEMBERSHIP_MODEL, type Membership } from '../src/circles/membership.schema';
import { configureApp } from '../src/common/http/configure-app';
import { IDENTITY_VERIFIER } from '../src/firebase/identity-verifier';
import { USER_MODEL, type User } from '../src/users/user.schema';
import { FAKE_APP_CHECK_TOKEN, FakeIdentityVerifier } from './support/fake-identity-verifier';

describe('Circles endpoints (e2e)', () => {
  const identity = new FakeIdentityVerifier();
  let app: INestApplication;
  let server: App;
  let users: Model<User>;
  let circles: Model<Circle>;
  let memberships: Model<Membership>;

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({
      imports: [AppModule],
    })
      .overrideProvider(IDENTITY_VERIFIER)
      .useValue(identity)
      .compile();

    app = moduleRef.createNestApplication({ logger: false });
    configureApp(app);
    await app.init();

    server = app.getHttpServer() as App;
    users = app.get<Model<User>>(getModelToken(USER_MODEL));
    circles = app.get<Model<Circle>>(getModelToken(CIRCLE_MODEL));
    memberships = app.get<Model<Membership>>(getModelToken(MEMBERSHIP_MODEL));
    await circles.syncIndexes();
    await memberships.syncIndexes();
  });

  afterAll(async () => {
    await app.close();
  });

  function auth(req: request.Test, token: string): request.Test {
    return req
      .set('Authorization', `Bearer ${token}`)
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN);
  }

  async function createUser(uid: string, email: string, gender: User['gender']): Promise<string> {
    const token = identity.idToken(uid, { email, emailVerified: true });
    await auth(request(server).post('/v1/auth/session'), token).expect(201);
    await users.updateOne({ firebaseUid: uid }, { $set: { gender, name: uid } });
    return token;
  }

  it('rejects unauthenticated requests with 401', async () => {
    await request(server).get('/v1/circles').expect(401);
    await request(server).get('/v1/circles/mine').expect(401);
    await request(server).post('/v1/circles').send({}).expect(401);
  });

  it('creates circle, returns admin inviteCode, hides coordinates, and enforces search/preview/join/leave', async () => {
    const adminToken = await createUser('circ-admin', 'admin@example.edu', 'female');
    const memberToken = await createUser('circ-member', 'member@example.edu', 'female');
    const maleToken = await createUser('circ-male', 'male@example.edu', 'male');

    // Create women-only circle
    const createRes = await auth(request(server).post('/v1/circles'), adminToken)
      .send({
        name: 'Sunrise Girls PG',
        type: 'pg',
        city: 'Ghaziabad',
        location: { lat: 28.633149, lng: 77.446551 },
        landmark: 'Near ABES gate 2',
        womenOnly: true,
      })
      .expect(201);

    const created = createRes.body as CircleDetailDto & Record<string, unknown>;
    expect(created.myRole).toBe('admin');
    expect(created.verifiedBy).toBe('admin');
    expect(created.memberCount).toBe(1);
    expect(created.inviteCode).toBeDefined();
    expect(created.emailDomains).toEqual([]);
    expect(created.location).toBeUndefined();

    const stored = await circles.findById(created.id).lean<Circle>().exec();
    expect(stored?.location.coordinates).toEqual([77.4466, 28.6331]);

    // Search omits women-only for male, includes for female with rounded distance
    const maleSearch = await auth(
      request(server).get('/v1/circles?near=28.6331,77.4465'),
      maleToken,
    ).expect(200);
    const maleItems = (maleSearch.body as CircleListResponseDto).items;
    expect(maleItems.some((c) => c.id === created.id)).toBe(false);

    const femaleSearch = await auth(
      request(server).get('/v1/circles?near=28.6331,77.4465'),
      memberToken,
    ).expect(200);
    const hit = (femaleSearch.body as CircleListResponseDto).items.find((c) => c.id === created.id);
    expect(hit).toBeDefined();
    expect(hit?.approxDistanceM).toBe(0);
    expect('inviteCode' in (hit as unknown as Record<string, unknown>)).toBe(false);
    expect('location' in (hit as unknown as Record<string, unknown>)).toBe(false);

    // Preview invite code
    const previewRes = await auth(
      request(server).get(`/v1/circle-invites/${created.inviteCode}`),
      memberToken,
    ).expect(200);
    const preview = previewRes.body as CircleDto & Record<string, unknown>;
    expect(preview.id).toBe(created.id);
    expect(preview.isMember).toBe(false);
    expect(preview.inviteCode).toBeUndefined();

    // Invite link denied for non-member (403)
    const deniedLink = await auth(
      request(server).get(`/v1/circles/${created.id}/invite-link`),
      memberToken,
    ).expect(403);
    expect(deniedLink.body).toMatchObject({ error: { code: 'NOT_CIRCLE_MEMBER' } });

    // Male cannot join women-only circle (403)
    const maleJoin = await auth(request(server).post(`/v1/circles/${created.id}/join`), maleToken)
      .send({ code: created.inviteCode })
      .expect(403);
    expect(maleJoin.body).toMatchObject({ error: { code: 'WOMEN_ONLY_NOT_ALLOWED' } });

    // Female joins with code: gets CircleDetail WITHOUT inviteCode or emailDomains
    const joinRes = await auth(request(server).post(`/v1/circles/${created.id}/join`), memberToken)
      .send({ code: created.inviteCode })
      .expect(200);
    const joined = joinRes.body as CircleDetailDto & Record<string, unknown>;
    expect(joined.myRole).toBe('member');
    expect(joined.verifiedBy).toBe('code');
    expect(joined.memberCount).toBe(2);
    expect(joined.inviteCode).toBeUndefined();
    expect(joined.emailDomains).toBeUndefined();
    expect(joined.location).toBeUndefined();

    // Joining again returns 409 CIRCLE_ALREADY_MEMBER
    const dupJoin = await auth(request(server).post(`/v1/circles/${created.id}/join`), memberToken)
      .send({ code: created.inviteCode })
      .expect(409);
    expect(dupJoin.body).toMatchObject({ error: { code: 'CIRCLE_ALREADY_MEMBER' } });

    // Member can now read invite link
    const linkRes = await auth(
      request(server).get(`/v1/circles/${created.id}/invite-link`),
      memberToken,
    ).expect(200);
    expect(linkRes.body as InviteLinkDto).toEqual({
      code: created.inviteCode,
      url: `https://nearbae-in.web.app/join/${created.inviteCode}`,
    });

    // listMyCircles shows non-admin without inviteCode
    const mineRes = await auth(request(server).get('/v1/circles/mine'), memberToken).expect(200);
    const mineItem = (mineRes.body as CircleDetailListResponseDto).items[0] as CircleDetailDto &
      Record<string, unknown>;
    expect(mineItem.id).toBe(created.id);
    expect(mineItem.inviteCode).toBeUndefined();

    // Last admin cannot leave while member remains (409 LAST_ADMIN)
    const lastAdminLeave = await auth(
      request(server).delete(`/v1/circles/${created.id}/membership`),
      adminToken,
    ).expect(409);
    expect(lastAdminLeave.body).toMatchObject({ error: { code: 'LAST_ADMIN' } });

    // Member leaves (204)
    await auth(request(server).delete(`/v1/circles/${created.id}/membership`), memberToken).expect(
      204,
    );

    // Leaving again returns 404 NOT_CIRCLE_MEMBER
    const leaveAgain = await auth(
      request(server).delete(`/v1/circles/${created.id}/membership`),
      memberToken,
    ).expect(404);
    expect(leaveAgain.body).toMatchObject({ error: { code: 'NOT_CIRCLE_MEMBER' } });

    // Now sole admin can leave (204)
    await auth(request(server).delete(`/v1/circles/${created.id}/membership`), adminToken).expect(
      204,
    );
  });

  it('join-by-email matches verified domain and returns 409 for public webmail', async () => {
    const gmailToken = await createUser('circ-gmail', 'user@gmail.com', 'male');
    const noMatch = await auth(
      request(server).post('/v1/circles/join-by-email'),
      gmailToken,
    ).expect(409);
    expect(noMatch.body).toMatchObject({ error: { code: 'EMAIL_DOMAIN_NO_MATCH' } });

    const creatorToken = await createUser('circ-dom-admin', 'a@abes.ac.in', 'male');
    const createRes = await auth(request(server).post('/v1/circles'), creatorToken)
      .send({
        name: 'ABES Boys Hostel B',
        type: 'hostel',
        city: 'Ghaziabad',
        location: { lat: 28.6331, lng: 77.4465 },
        womenOnly: false,
      })
      .expect(201);
    const circleId = (createRes.body as CircleDetailDto).id;
    await circles.updateOne({ _id: circleId }, { $set: { emailDomains: ['abes.ac.in'] } });

    // ADR 0030 #7: signing in auto-joins; the explicit call then finds nothing new.
    const studentToken = await createUser('circ-dom-student', 'b@abes.ac.in', 'male');
    const mine = await auth(request(server).get('/v1/circles/mine'), studentToken).expect(200);
    const mineBody = mine.body as { items: CircleDetailDto[] };
    expect(mineBody.items).toHaveLength(1);
    expect(mineBody.items[0]?.id).toBe(circleId);
    expect(mineBody.items[0]?.verifiedBy).toBe('email');
    expect(mineBody.items[0]?.inviteCode).toBeUndefined();

    const joinEmailRes = await auth(
      request(server).post('/v1/circles/join-by-email'),
      studentToken,
    ).expect(200);
    expect((joinEmailRes.body as JoinByEmailResponseDto).joined).toEqual([]);
  });

  it('registers circles operationIds in Swagger /docs-json', async () => {
    const res = await request(server).get('/docs-json').expect(200);
    const doc = res.body as {
      paths?: Record<string, Record<string, { operationId?: string }>>;
    };
    expect(doc.paths?.['/v1/circles']?.get?.operationId).toBe('searchCircles');
    expect(doc.paths?.['/v1/circles']?.post?.operationId).toBe('createCircle');
    expect(doc.paths?.['/v1/circles/mine']?.get?.operationId).toBe('listMyCircles');
    expect(doc.paths?.['/v1/circle-invites/{code}']?.get?.operationId).toBe('previewInvite');
    expect(doc.paths?.['/v1/circles/join-by-email']?.post?.operationId).toBe('joinCirclesByEmail');
    expect(doc.paths?.['/v1/circles/{circleId}/join']?.post?.operationId).toBe('joinCircle');
    expect(doc.paths?.['/v1/circles/{circleId}/membership']?.delete?.operationId).toBe(
      'leaveCircle',
    );
    expect(doc.paths?.['/v1/circles/{circleId}/invite-link']?.get?.operationId).toBe(
      'getInviteLink',
    );
  });

  it('throttles the 4th POST /v1/circles by the same user within 24h with 429 THROTTLED', async () => {
    const creatorToken = await createUser('circ-limit', 'limit@example.edu', 'male');

    for (let i = 1; i <= 3; i += 1) {
      await auth(request(server).post('/v1/circles'), creatorToken)
        .send({
          name: `Limit Test Hostel ${i}`,
          type: 'hostel',
          city: 'Ghaziabad',
          location: { lat: 28.6331, lng: 77.4465 },
          womenOnly: false,
        })
        .expect(201);
    }

    const fourth = await auth(request(server).post('/v1/circles'), creatorToken)
      .send({
        name: 'Limit Test Hostel 4',
        type: 'hostel',
        city: 'Ghaziabad',
        location: { lat: 28.6331, lng: 77.4465 },
        womenOnly: false,
      })
      .expect(429);
    expect(fourth.body).toMatchObject({ error: { code: 'THROTTLED' } });
  });

  it('locks invite checks after 10 mixed wrong codes without locking another user', async () => {
    const adminToken = await createUser('circ-lock-admin', 'lock-admin@example.edu', 'male');
    const lockedToken = await createUser('circ-lock-user', 'lock-user@example.edu', 'male');
    const otherToken = await createUser('circ-lock-other', 'lock-other@example.edu', 'male');

    const createRes = await auth(request(server).post('/v1/circles'), adminToken)
      .send({
        name: 'Lockout Test Hostel',
        type: 'hostel',
        city: 'Ghaziabad',
        location: { lat: 28.6331, lng: 77.4465 },
        womenOnly: false,
      })
      .expect(201);
    const created = createRes.body as CircleDetailDto;
    const rightCode = created.inviteCode as string;
    const wrongCode = rightCode === '00000000' ? 'ZZZZZZZZ' : '00000000';

    // 10 wrong attempts split across join and preview (shared counter).
    for (let i = 0; i < 5; i += 1) {
      const joinErr = await auth(
        request(server).post(`/v1/circles/${created.id}/join`),
        lockedToken,
      )
        .send({ code: wrongCode })
        .expect(404);
      expect(joinErr.body).toMatchObject({ error: { code: 'CIRCLE_CODE_INVALID' } });

      const previewErr = await auth(
        request(server).get(`/v1/circle-invites/${wrongCode}`),
        lockedToken,
      ).expect(404);
      expect(previewErr.body).toMatchObject({ error: { code: 'CIRCLE_CODE_INVALID' } });
    }

    // 11th request with the RIGHT code is locked.
    const lockedRes = await auth(
      request(server).post(`/v1/circles/${created.id}/join`),
      lockedToken,
    )
      .send({ code: rightCode })
      .expect(429);
    expect(lockedRes.body).toMatchObject({ error: { code: 'INVITE_ATTEMPTS_LOCKED' } });

    const lockedPreview = await auth(
      request(server).get(`/v1/circle-invites/${rightCode}`),
      lockedToken,
    ).expect(429);
    expect(lockedPreview.body).toMatchObject({ error: { code: 'INVITE_ATTEMPTS_LOCKED' } });

    // A different user is not locked and can preview/join normally.
    const otherPreview = await auth(
      request(server).get(`/v1/circle-invites/${rightCode}`),
      otherToken,
    ).expect(200);
    expect((otherPreview.body as CircleDto).id).toBe(created.id);
  });

  it('rejects POST /v1/circles/join-by-email with 401 EMAIL_NOT_VERIFIED when emailVerified is false', async () => {
    await createUser('circ-unverified', 'unverified@abes.ac.in', 'male');
    const unverifiedToken = identity.idToken('circ-unverified', {
      email: 'unverified@abes.ac.in',
      emailVerified: false,
    });

    const res = await auth(
      request(server).post('/v1/circles/join-by-email'),
      unverifiedToken,
    ).expect(401);
    expect(res.body).toMatchObject({ error: { code: 'EMAIL_NOT_VERIFIED' } });
  });

  it('denies preview of a women-only circle invite to a male user and allows a female user', async () => {
    const adminToken = await createUser('circ-wo-admin', 'wo-admin@example.edu', 'female');
    const maleToken = await createUser('circ-wo-male', 'wo-male@example.edu', 'male');
    const femaleToken = await createUser('circ-wo-female', 'wo-female@example.edu', 'female');

    const createRes = await auth(request(server).post('/v1/circles'), adminToken)
      .send({
        name: 'Lotus Women PG',
        type: 'pg',
        city: 'Ghaziabad',
        location: { lat: 28.6331, lng: 77.4465 },
        womenOnly: true,
      })
      .expect(201);
    const created = createRes.body as CircleDetailDto;

    const maleRes = await auth(
      request(server).get(`/v1/circle-invites/${created.inviteCode}`),
      maleToken,
    ).expect(403);
    expect(maleRes.body).toMatchObject({ error: { code: 'WOMEN_ONLY_NOT_ALLOWED' } });

    const femaleRes = await auth(
      request(server).get(`/v1/circle-invites/${created.inviteCode}`),
      femaleToken,
    ).expect(200);
    expect((femaleRes.body as CircleDto).id).toBe(created.id);
  });
});

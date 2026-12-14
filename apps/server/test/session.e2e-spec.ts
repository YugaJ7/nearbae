import type { INestApplication } from '@nestjs/common';
import { getModelToken } from '@nestjs/mongoose';
import { Test } from '@nestjs/testing';
import type { Model } from 'mongoose';
import request from 'supertest';
import type { App } from 'supertest/types';

import { ADMIN_UIDS } from '../src/admin/admin.guard';
import { AppModule } from '../src/app.module';
import type { CircleDetailDto } from '../src/circles/circles.dto';
import { configureApp } from '../src/common/http/configure-app';
import { IDENTITY_VERIFIER } from '../src/firebase/identity-verifier';
import type { SessionResponseDto } from '../src/session/session.dto';
import { USER_MODEL, type User } from '../src/users/user.schema';
import { FAKE_APP_CHECK_TOKEN, FakeIdentityVerifier } from './support/fake-identity-verifier';

const SESSION = '/v1/auth/session';
const PLATFORM_ADMIN_UID = 'sess-platform-admin';

describe('POST /v1/auth/session (e2e)', () => {
  const identity = new FakeIdentityVerifier();
  let app: INestApplication;
  let server: App;
  let users: Model<User>;

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({
      imports: [AppModule],
    })
      .overrideProvider(IDENTITY_VERIFIER)
      .useValue(identity)
      .overrideProvider(ADMIN_UIDS)
      .useValue([PLATFORM_ADMIN_UID])
      .compile();
    app = moduleRef.createNestApplication({ logger: false });
    configureApp(app);
    await app.init();
    server = app.getHttpServer() as App;
    users = app.get<Model<User>>(getModelToken(USER_MODEL));
  });

  afterAll(async () => {
    await app.close();
  });

  function post(token: string): request.Test {
    return request(server)
      .post(SESSION)
      .set('Authorization', `Bearer ${token}`)
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN);
  }

  it('201 creates the user on first sign-in, then 200 for the same account', async () => {
    const token = identity.idToken('sess-new', { email: 'Neha@SESSION-TEST.ac.in' });

    const first = await post(token).expect(201);
    expect(first.body).toMatchObject({
      isNewUser: true,
      needsOnboarding: { legal: true, profile: true, circle: true },
      autoJoinedCircleIds: [],
      user: {
        email: 'neha@session-test.ac.in',
        emailDomain: 'session-test.ac.in',
        name: null,
        gender: null,
        upiId: null,
        status: 'active',
        verified: false,
        legal: null,
        activeGroupId: null,
        activeIntentId: null,
        avatar: { type: 'initial' },
      },
    });
    const created = first.body as SessionResponseDto;
    expect(created.user.id).toMatch(/^[a-f0-9]{24}$/);
    expect(created.user).not.toHaveProperty('firebaseUid');

    const second = await post(token).expect(200);
    expect(second.body).toMatchObject({ isNewUser: false, user: { id: created.user.id } });
    expect(await users.countDocuments({ firebaseUid: 'sess-new' })).toBe(1);
  });

  it('reports legal and profile done for a user who completed them', async () => {
    const token = identity.idToken('sess-done');
    await post(token).expect(201);
    const at = new Date();
    await users.updateOne(
      { firebaseUid: 'sess-done' },
      {
        name: 'Aditi',
        gender: 'female',
        legal: { termsVersion: '1.0', privacyVersion: '1.0', acceptedAt: at, ageConfirmedAt: at },
      },
    );

    const res = await post(token).expect(200);
    expect((res.body as SessionResponseDto).needsOnboarding).toEqual({
      legal: false,
      profile: false,
      circle: true,
    });
  });

  it('401 EMAIL_NOT_VERIFIED for an unverified email, without creating a user', async () => {
    const token = identity.idToken('sess-unverified', { emailVerified: false });
    const res = await post(token).expect(401);
    expect(res.body).toMatchObject({ error: { code: 'EMAIL_NOT_VERIFIED' } });
    expect(await users.countDocuments({ firebaseUid: 'sess-unverified' })).toBe(0);
  });

  it.each([
    ['suspended', 'ACCOUNT_SUSPENDED'],
    ['deleted', 'ACCOUNT_DELETED'],
  ])('403 for a %s user, never re-created', async (status, code) => {
    const uid = `sess-${status}`;
    const token = identity.idToken(uid);
    await post(token).expect(201);
    await users.updateOne({ firebaseUid: uid }, { status });

    const res = await post(token).expect(403);
    expect(res.body).toMatchObject({ error: { code } });
    expect(await users.countDocuments({ firebaseUid: uid })).toBe(1);
  });

  it('403 email_in_use when another account holds the email', async () => {
    await post(identity.idToken('sess-owner', { email: 'shared@abes.ac.in' })).expect(201);
    const res = await post(identity.idToken('sess-other', { email: 'SHARED@abes.ac.in' })).expect(
      403,
    );
    expect(res.body).toMatchObject({
      error: { code: 'FORBIDDEN', details: { reason: 'email_in_use' } },
    });
  });

  it('checks revocation (ADR 0025 rule 2)', async () => {
    const token = identity.idToken('sess-revoked');
    identity.revoke('sess-revoked');
    const res = await post(token).expect(401);
    expect(res.body).toMatchObject({ error: { code: 'UNAUTHENTICATED' } });
    expect(identity.calls.at(-1)).toEqual({ token, checkRevoked: true });
  });

  it('401 without an ID token and 401 APP_CHECK_FAILED without App Check', async () => {
    await request(server)
      .post(SESSION)
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN)
      .expect(401);
    const res = await request(server)
      .post(SESSION)
      .set('Authorization', `Bearer ${identity.idToken('sess-no-appcheck')}`)
      .expect(401);
    expect(res.body).toMatchObject({ error: { code: 'APP_CHECK_FAILED' } });
  });

  it('426 UPDATE_REQUIRED below the minimum app version', async () => {
    const res = await post(identity.idToken('sess-old-app'))
      .set('X-App-Version', '0.0.0')
      .expect(426);
    expect(res.body).toMatchObject({ error: { code: 'UPDATE_REQUIRED' } });
  });

  it('auto-joins matching verified email domain circles and skips women-only for male users', async () => {
    const creatorToken = identity.idToken('sess-auto-creator', {
      email: 'creator@other.edu',
      emailVerified: true,
    });
    await post(creatorToken).expect(201);
    await users.updateOne(
      { firebaseUid: 'sess-auto-creator' },
      { $set: { name: 'Creator', gender: 'female' } },
    );

    const openRes = await request(server)
      .post('/v1/circles')
      .set('Authorization', `Bearer ${creatorToken}`)
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN)
      .send({
        name: 'AutoJoin Open Hostel',
        type: 'hostel',
        city: 'Ghaziabad',
        location: { lat: 28.6331, lng: 77.4465 },
        womenOnly: false,
      })
      .expect(201);
    const openCircleId = (openRes.body as CircleDetailDto).id;

    const womenRes = await request(server)
      .post('/v1/circles')
      .set('Authorization', `Bearer ${creatorToken}`)
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN)
      .send({
        name: 'AutoJoin Women Hostel',
        type: 'hostel',
        city: 'Ghaziabad',
        location: { lat: 28.6332, lng: 77.4466 },
        womenOnly: true,
      })
      .expect(201);
    const womenCircleId = (womenRes.body as CircleDetailDto).id;

    const adminToken = identity.idToken(PLATFORM_ADMIN_UID, { admin: true });
    for (const circleId of [openCircleId, womenCircleId]) {
      await request(server)
        .patch(`/v1/admin/circles/${circleId}`)
        .set('Authorization', `Bearer ${adminToken}`)
        .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN)
        .send({ emailDomains: ['autojoin.edu'] })
        .expect(200);
    }

    // New user with matching verified email joins only the open circle.
    const studentRes = await post(
      identity.idToken('sess-auto-student', { email: 'neha@autojoin.edu', emailVerified: true }),
    ).expect(201);
    const studentBody = studentRes.body as SessionResponseDto;
    expect(studentBody.autoJoinedCircleIds).toEqual([openCircleId]);
    expect(studentBody.user.verified).toBe(true);
    expect(studentBody.needsOnboarding.circle).toBe(false);

    // Existing male user signing in with the matching email skips the women-only circle.
    const maleToken = identity.idToken('sess-auto-male', {
      email: 'rohan@nomatch.edu',
      emailVerified: true,
    });
    await post(maleToken).expect(201);
    await users.updateOne({ firebaseUid: 'sess-auto-male' }, { $set: { gender: 'male' } });

    // The domain comes from the current token's verified email, not the stored one.
    const maleRes = await post(
      identity.idToken('sess-auto-male', { email: 'rohan@autojoin.edu', emailVerified: true }),
    ).expect(200);
    const maleBody = maleRes.body as SessionResponseDto;
    expect(maleBody.autoJoinedCircleIds).toEqual([openCircleId]);
    expect(maleBody.autoJoinedCircleIds).not.toContain(womenCircleId);
    expect(maleBody.user.verified).toBe(true);
    expect(maleBody.needsOnboarding.circle).toBe(false);
  });
});

import type { INestApplication } from '@nestjs/common';
import { getModelToken } from '@nestjs/mongoose';
import type { Model } from 'mongoose';
import request from 'supertest';
import type { App } from 'supertest/types';

import type { SessionResponseDto } from '../src/session/session.dto';
import { USER_MODEL, type User } from '../src/users/user.schema';
import { FAKE_APP_CHECK_TOKEN, FakeIdentityVerifier } from './support/fake-identity-verifier';
import { createTestApp } from './support/test-app';

const SESSION = '/v1/auth/session';

describe('POST /v1/auth/session (e2e)', () => {
  const identity = new FakeIdentityVerifier();
  let app: INestApplication;
  let server: App;
  let users: Model<User>;

  beforeAll(async () => {
    app = await createTestApp(identity);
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
    const token = identity.idToken('sess-new', { email: 'Neha@ABES.ac.in' });

    const first = await post(token).expect(201);
    expect(first.body).toMatchObject({
      isNewUser: true,
      needsOnboarding: { legal: true, profile: true, circle: true },
      autoJoinedCircleIds: [],
      user: {
        email: 'neha@abes.ac.in',
        emailDomain: 'abes.ac.in',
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
      .set('X-App-Version', '0.9.0')
      .expect(426);
    expect(res.body).toMatchObject({ error: { code: 'UPDATE_REQUIRED' } });
  });
});

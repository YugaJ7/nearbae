import type { INestApplication } from '@nestjs/common';
import { getModelToken } from '@nestjs/mongoose';
import type { Model } from 'mongoose';
import request from 'supertest';
import type { App } from 'supertest/types';

import type { MeDto } from '../src/users/me.dto';
import { USER_MODEL, type User, type UserSettings } from '../src/users/user.schema';
import { FAKE_APP_CHECK_TOKEN, FakeIdentityVerifier } from './support/fake-identity-verifier';
import { createTestApp } from './support/test-app';

const SESSION = '/v1/auth/session';
const ME = '/v1/me';
const ME_SETTINGS = '/v1/me/settings';

function makeSettings(overrides: Partial<UserSettings> = {}): UserSettings {
  return {
    notifications: {
      nearby_orders: false,
      requests: true,
      order_updates: false,
      order_runs: true,
      messages: false,
    },
    womenOnlyRadar: false,
    verifiedOnly: true,
    theme: 'dark',
    ...overrides,
  };
}

describe('PUT /v1/me/settings (e2e)', () => {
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

  function startSession(token: string): request.Test {
    return request(server)
      .post(SESSION)
      .set('Authorization', `Bearer ${token}`)
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN);
  }

  function putSettings(token: string, body: Record<string, unknown>): request.Test {
    return request(server)
      .put(ME_SETTINGS)
      .set('Authorization', `Bearer ${token}`)
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN)
      .send(body);
  }

  function getMe(token: string): request.Test {
    return request(server)
      .get(ME)
      .set('Authorization', `Bearer ${token}`)
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN);
  }

  it('replaces settings, returns them, and persists to GET /v1/me', async () => {
    const uid = 'settings-replace-ok';
    const token = identity.idToken(uid);
    await startSession(token).expect(201);
    await users.updateOne({ firebaseUid: uid }, { $set: { gender: 'female' } });

    const payload = makeSettings({ womenOnlyRadar: true, theme: 'light' });
    const res = await putSettings(token, payload as unknown as Record<string, unknown>).expect(200);
    expect(res.body).toEqual(payload);

    const me = (await getMe(token).expect(200)).body as MeDto;
    expect(me.settings).toEqual(payload);
  });

  it('returns 400 VALIDATION_FAILED for unknown fields or invalid payload', async () => {
    const token = identity.idToken('settings-validation');
    await startSession(token).expect(201);

    const base = makeSettings();

    const unknownTop = await putSettings(token, {
      ...base,
      extra: true,
    }).expect(400);
    expect(unknownTop.body).toMatchObject({ error: { code: 'VALIDATION_FAILED' } });

    const unknownNested = await putSettings(token, {
      ...base,
      notifications: {
        ...base.notifications,
        promo: true,
      },
    }).expect(400);
    expect(unknownNested.body).toMatchObject({ error: { code: 'VALIDATION_FAILED' } });

    const badTheme = await putSettings(token, {
      ...base,
      theme: 'sepia',
    }).expect(400);
    expect(badTheme.body).toMatchObject({ error: { code: 'VALIDATION_FAILED' } });
  });

  it('returns 403 WOMEN_ONLY_NOT_ALLOWED when womenOnlyRadar is true for non-female or unset gender', async () => {
    const maleUid = 'settings-women-only-male';
    const maleToken = identity.idToken(maleUid);
    await startSession(maleToken).expect(201);
    await users.updateOne({ firebaseUid: maleUid }, { $set: { gender: 'male' } });

    const maleRes = await putSettings(
      maleToken,
      makeSettings({ womenOnlyRadar: true }) as unknown as Record<string, unknown>,
    ).expect(403);
    expect(maleRes.body).toMatchObject({ error: { code: 'WOMEN_ONLY_NOT_ALLOWED' } });

    const unsetUid = 'settings-women-only-unset';
    const unsetToken = identity.idToken(unsetUid);
    await startSession(unsetToken).expect(201);

    const unsetRes = await putSettings(
      unsetToken,
      makeSettings({ womenOnlyRadar: true }) as unknown as Record<string, unknown>,
    ).expect(403);
    expect(unsetRes.body).toMatchObject({ error: { code: 'WOMEN_ONLY_NOT_ALLOWED' } });
  });

  it('checks token revocation on PUT /v1/me/settings', async () => {
    const uid = 'settings-revoked';
    const token = identity.idToken(uid);
    await startSession(token).expect(201);
    identity.revoke(uid);

    const res = await putSettings(
      token,
      makeSettings() as unknown as Record<string, unknown>,
    ).expect(401);
    expect(res.body).toMatchObject({ error: { code: 'UNAUTHENTICATED' } });
    expect(identity.calls.at(-1)).toEqual({ token, checkRevoked: true });
  });

  it('registers replaceSettings operationId in Swagger /docs-json', async () => {
    const res = await request(server).get('/docs-json').expect(200);
    const doc = res.body as {
      paths?: Record<string, Record<string, { operationId?: string }>>;
    };
    expect(doc.paths?.['/v1/me/settings']?.put?.operationId).toBe('replaceSettings');
  });
});

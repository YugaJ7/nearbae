import type { INestApplication, Type } from '@nestjs/common';
import { getModelToken } from '@nestjs/mongoose';
import { Test } from '@nestjs/testing';
import type { Model } from 'mongoose';
import request from 'supertest';
import type { App } from 'supertest/types';

import { ADMIN_UIDS } from '../src/admin/admin.guard';
import { configureApp } from '../src/common/http/configure-app';
import type { DevSeedResponseDto } from '../src/dev/dev-seed.dto';
import { IDENTITY_VERIFIER } from '../src/firebase/identity-verifier';
import { INTENT_MODEL, type Intent } from '../src/intents/intent.schema';
import type { NearbyResponseDto } from '../src/nearby/nearby.mapper';
import { USER_MODEL, type User } from '../src/users/user.schema';
import { FAKE_APP_CHECK_TOKEN, FakeIdentityVerifier } from './support/fake-identity-verifier';
import { onboard } from './support/onboard';

const ADMIN_UID = 'dev-seed-admin-1';
const ORIGIN = { lat: 28.6331, lng: 77.4465 };

describe('/v1/dev/seed (e2e)', () => {
  const identity = new FakeIdentityVerifier();
  let app: INestApplication;
  let server: App;
  let users: Model<User>;
  let intents: Model<Intent>;

  beforeAll(async () => {
    process.env.ENABLE_DEV_ROUTES = 'true';
    // eslint-disable-next-line @typescript-eslint/no-require-imports
    const { AppModule } = require('../src/app.module') as { AppModule: Type };

    const moduleRef = await Test.createTestingModule({
      imports: [AppModule],
    })
      .overrideProvider(IDENTITY_VERIFIER)
      .useValue(identity)
      .overrideProvider(ADMIN_UIDS)
      .useValue([ADMIN_UID])
      .compile();

    app = moduleRef.createNestApplication({ logger: false });
    configureApp(app);
    await app.init();

    server = app.getHttpServer() as App;
    users = app.get<Model<User>>(getModelToken(USER_MODEL));
    intents = app.get<Model<Intent>>(getModelToken(INTENT_MODEL));
    await users.syncIndexes();
    await intents.syncIndexes();
  });

  beforeEach(async () => {
    await intents.deleteMany({});
    await users.deleteMany({});
  });

  afterAll(async () => {
    await app.close();
  });

  function auth(req: request.Test, token: string): request.Test {
    return req
      .set('Authorization', `Bearer ${token}`)
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN);
  }

  it('403 FORBIDDEN for non-admin token on POST and DELETE', async () => {
    const token = identity.idToken('regular-user', { admin: false });
    const postRes = await auth(request(server).post('/v1/dev/seed'), token)
      .send({ ...ORIGIN, count: 2 })
      .expect(403);
    expect(postRes.body).toMatchObject({ error: { code: 'FORBIDDEN' } });

    const delRes = await auth(request(server).delete('/v1/dev/seed'), token).expect(403);
    expect(delRes.body).toMatchObject({ error: { code: 'FORBIDDEN' } });
  });

  it('401 UNAUTHENTICATED for revoked admin token (@CheckRevoked)', async () => {
    const revokedUid = 'revoked-dev-admin';
    const token = identity.idToken(revokedUid, { admin: true });
    identity.revoke(revokedUid);

    const res = await auth(request(server).post('/v1/dev/seed'), token)
      .send({ ...ORIGIN, count: 1 })
      .expect(401);
    expect(res.body).toMatchObject({ error: { code: 'UNAUTHENTICATED' } });
  });

  it('seeds users/intents visible in GET /v1/nearby and clears only seed docs on DELETE', async () => {
    const adminToken = identity.idToken(ADMIN_UID, { admin: true });
    const seedRes = await auth(request(server).post('/v1/dev/seed'), adminToken)
      .send({
        ...ORIGIN,
        count: 4,
        radiusM: 500,
        platforms: ['blinkit'],
        autoRespond: { enabled: true, minDelayS: 5, maxDelayS: 40, acceptRatio: 0.6 },
      })
      .expect(201);

    const seeded = seedRes.body as DevSeedResponseDto;
    expect(seeded.userIds).toHaveLength(4);
    expect(seeded.intentIds).toHaveLength(4);

    // Onboard a real user and post an intent at the same origin with radiusM 500.
    const realToken = identity.idToken('real-user-1', {
      email: 'real@example.com',
      emailVerified: true,
    });
    await auth(request(server).post('/v1/auth/session'), realToken).expect(201);
    await onboard(server, realToken, 'Real User');

    await auth(request(server).post('/v1/intents'), realToken)
      .send({
        platform: 'blinkit',
        cartValueInr: 50,
        freeDeliveryGapInr: 50,
        radiusM: 500,
        location: ORIGIN,
      })
      .expect(201);

    const nearbyRes = await auth(request(server).get('/v1/nearby'), realToken).expect(200);
    const nearbyBody = nearbyRes.body as NearbyResponseDto;
    expect(nearbyBody.items).toHaveLength(4);

    // Clear seed docs; real user and real intent must remain untouched.
    await auth(request(server).delete('/v1/dev/seed'), adminToken).expect(204);

    expect(await users.countDocuments({ isSeed: true })).toBe(0);
    expect(await intents.countDocuments({ isSeed: true })).toBe(0);
    expect(await users.countDocuments({ firebaseUid: 'real-user-1' })).toBe(1);
    expect(await intents.countDocuments({ status: 'active' })).toBe(1);
  });
});

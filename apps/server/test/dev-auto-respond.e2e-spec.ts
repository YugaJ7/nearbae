import type { INestApplication, Type } from '@nestjs/common';
import { getModelToken } from '@nestjs/mongoose';
import { Test } from '@nestjs/testing';
import type { Model } from 'mongoose';
import request from 'supertest';
import type { App } from 'supertest/types';

import { ADMIN_UIDS } from '../src/admin/admin.guard';
import { configureApp } from '../src/common/http/configure-app';
import type { DevSeedResponseDto } from '../src/dev/dev-seed.dto';
import { SeedAutoResponder } from '../src/dev/seed-auto-responder';
import { IDENTITY_VERIFIER } from '../src/firebase/identity-verifier';
import { GROUP_MODEL, type Group } from '../src/groups/group.schema';
import { INTENT_MODEL, type Intent } from '../src/intents/intent.schema';
import { LocationWriteLimiter } from '../src/intents/location-write-limiter';
import { REQUEST_MODEL, type Request } from '../src/requests/request.schema';
import type { RequestDto } from '../src/requests/requests.dto';
import { USER_MODEL, type User } from '../src/users/user.schema';
import { FAKE_APP_CHECK_TOKEN, FakeIdentityVerifier } from './support/fake-identity-verifier';
import { onboard } from './support/onboard';

const ADMIN_UID = 'dev-auto-respond-admin';
const ORIGIN = { lat: 28.6331, lng: 77.4465 };
const POLL_INTERVAL_MS = 200;
const POLL_TIMEOUT_MS = 5_000;

describe('/v1/dev/seed autoRespond (e2e)', () => {
  const identity = new FakeIdentityVerifier();
  let app: INestApplication;
  let server: App;
  let users: Model<User>;
  let intents: Model<Intent>;
  let requests: Model<Request>;
  let groups: Model<Group>;
  let userSeq = 0;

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
    jest.spyOn(app.get(LocationWriteLimiter), 'assertAllowed').mockImplementation(() => undefined);

    server = app.getHttpServer() as App;
    users = app.get<Model<User>>(getModelToken(USER_MODEL));
    intents = app.get<Model<Intent>>(getModelToken(INTENT_MODEL));
    requests = app.get<Model<Request>>(getModelToken(REQUEST_MODEL));
    groups = app.get<Model<Group>>(getModelToken(GROUP_MODEL));

    await Promise.all([
      users.syncIndexes(),
      intents.syncIndexes(),
      requests.syncIndexes(),
      groups.syncIndexes(),
    ]);
  });

  beforeEach(async () => {
    app.get(SeedAutoResponder).reset();
    await Promise.all([
      requests.deleteMany({}),
      groups.deleteMany({}),
      intents.deleteMany({}),
      users.deleteMany({}),
    ]);
  });

  afterAll(async () => {
    await app.close();
  });

  function auth(req: request.Test, token: string): request.Test {
    return req
      .set('Authorization', `Bearer ${token}`)
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN);
  }

  async function createOnboardedUserWithIntent(): Promise<string> {
    userSeq += 1;
    const uid = `auto-respond-u-${userSeq}`;
    const token = identity.idToken(uid, { email: `${uid}@example.com`, emailVerified: true });
    await auth(request(server).post('/v1/auth/session'), token).expect(201);
    await onboard(server, token, `User ${userSeq}`);
    await auth(request(server).post('/v1/intents'), token)
      .send({
        mode: 'need_item',
        platform: 'blinkit',
        itemName: 'Amul milk',
        amountInr: 40,
        radiusM: 500,
        location: ORIGIN,
      })
      .expect(201);
    return token;
  }

  async function pollRequestStatus(
    token: string,
    requestId: string,
    expectedStatus: RequestDto['status'],
  ): Promise<RequestDto> {
    const deadline = Date.now() + POLL_TIMEOUT_MS;
    while (Date.now() < deadline) {
      const res = await auth(request(server).get(`/v1/requests/${requestId}`), token).expect(200);
      const body = res.body as RequestDto;
      if (body.status === expectedStatus) {
        return body;
      }
      await new Promise((resolve) => setTimeout(resolve, POLL_INTERVAL_MS));
    }
    throw new Error(`Timed out waiting for request ${requestId} to reach status ${expectedStatus}`);
  }

  it('automatically accepts an incoming request when acceptRatio is 1 and creates a group', async () => {
    const userToken = await createOnboardedUserWithIntent();
    const adminToken = identity.idToken(ADMIN_UID, { admin: true });

    const seedRes = await auth(request(server).post('/v1/dev/seed'), adminToken)
      .send({
        ...ORIGIN,
        count: 1,
        radiusM: 500,
        platforms: ['blinkit'],
        autoRespond: { enabled: true, minDelayS: 0, maxDelayS: 1, acceptRatio: 1 },
      })
      .expect(201);
    const seeded = seedRes.body as DevSeedResponseDto;
    expect(seeded.intentIds).toHaveLength(1);

    const sendRes = await auth(request(server).post('/v1/requests'), userToken)
      .send({ toIntentId: seeded.intentIds[0] })
      .expect(201);
    const sent = sendRes.body as RequestDto;
    expect(sent.status).toBe('pending');

    const accepted = await pollRequestStatus(userToken, sent.id, 'accepted');
    expect(accepted.groupId).toBeTruthy();

    await auth(request(server).delete('/v1/dev/seed'), adminToken).expect(204);
  });

  it('automatically declines an incoming request when acceptRatio is 0', async () => {
    const userToken = await createOnboardedUserWithIntent();
    const adminToken = identity.idToken(ADMIN_UID, { admin: true });

    const seedRes = await auth(request(server).post('/v1/dev/seed'), adminToken)
      .send({
        ...ORIGIN,
        count: 1,
        radiusM: 500,
        platforms: ['blinkit'],
        autoRespond: { enabled: true, minDelayS: 0, maxDelayS: 1, acceptRatio: 0 },
      })
      .expect(201);
    const seeded = seedRes.body as DevSeedResponseDto;
    expect(seeded.intentIds).toHaveLength(1);

    const sendRes = await auth(request(server).post('/v1/requests'), userToken)
      .send({ toIntentId: seeded.intentIds[0] })
      .expect(201);
    const sent = sendRes.body as RequestDto;
    expect(sent.status).toBe('pending');

    const declined = await pollRequestStatus(userToken, sent.id, 'declined');
    expect(declined.groupId).toBeNull();

    await auth(request(server).delete('/v1/dev/seed'), adminToken).expect(204);
  });
});

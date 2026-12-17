import type { INestApplication, Type } from '@nestjs/common';
import { getModelToken } from '@nestjs/mongoose';
import { Test } from '@nestjs/testing';
import { type Model, Types } from 'mongoose';
import request from 'supertest';
import type { App } from 'supertest/types';

import { ADMIN_UIDS } from '../src/admin/admin.guard';
import { configureApp } from '../src/common/http/configure-app';
import { IDENTITY_VERIFIER } from '../src/firebase/identity-verifier';
import { GROUP_MODEL, type Group } from '../src/groups/group.schema';
import type { GroupDto } from '../src/groups/groups.mapper';
import { INTENT_MODEL, type Intent } from '../src/intents/intent.schema';
import type { IntentDto } from '../src/intents/intents.dto';
import { REQUEST_MODEL, type Request } from '../src/requests/request.schema';
import type { RequestAcceptedDto, RequestDto } from '../src/requests/requests.dto';
import { USER_MODEL, type User } from '../src/users/user.schema';
import { FAKE_APP_CHECK_TOKEN, FakeIdentityVerifier } from './support/fake-identity-verifier';
import { onboard } from './support/onboard';

const ADMIN_UID = 'dev-groups-admin-1';
const ORIGIN = { lat: 28.6331, lng: 77.4465 };
const NEAR_30M = { lat: 28.6334, lng: 77.4465 };

describe('/v1/groups & /v1/dev/groups (e2e)', () => {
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
    await Promise.all([
      requests.deleteMany({}),
      groups.deleteMany({}),
      intents.deleteMany({}),
      users.deleteMany({}),
    ]);
  });

  afterAll(async () => {
    delete process.env.ENABLE_DEV_ROUTES;
    await app.close();
  });

  function auth(req: request.Test, token: string): request.Test {
    return req
      .set('Authorization', `Bearer ${token}`)
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN);
  }

  async function createOnboardedUser(name: string): Promise<{ token: string; userId: string }> {
    userSeq += 1;
    const uid = `grp-u-${userSeq}`;
    const token = identity.idToken(uid, { email: `${uid}@example.com`, emailVerified: true });
    await auth(request(server).post('/v1/auth/session'), token).expect(201);
    await onboard(server, token, name);
    const doc = await users.findOne({ firebaseUid: uid }).lean<User>().exec();
    if (doc === null) throw new Error(`User not found for ${uid}`);
    return { token, userId: doc._id.toHexString() };
  }

  async function postIntent(
    token: string,
    location: { readonly lat: number; readonly lng: number },
  ): Promise<IntentDto> {
    const res = await auth(request(server).post('/v1/intents'), token)
      .send({
        platform: 'blinkit',
        cartValueInr: 40,
        freeDeliveryGapInr: 159,
        radiusM: 50,
        location,
      })
      .expect(201);
    return res.body as IntentDto;
  }

  it('GET /v1/groups/:groupId validates groupId and returns 404 for non-members', async () => {
    const user = await createOnboardedUser('Solo');
    await auth(request(server).get('/v1/groups/invalid-id'), user.token).expect(400);
    await auth(
      request(server).get(`/v1/groups/${new Types.ObjectId().toHexString()}`),
      user.token,
    ).expect(404);
  });

  // Case 18
  it('18. dev close -> 204; members activeGroupId null; every member intent ended', async () => {
    const sender = await createOnboardedUser('DevJoiner');
    const host = await createOnboardedUser('DevHost');
    const senderIntent = await postIntent(sender.token, ORIGIN);
    const hostIntent = await postIntent(host.token, NEAR_30M);

    const sent = (
      await auth(request(server).post('/v1/requests'), sender.token)
        .send({ toIntentId: hostIntent.id })
        .expect(201)
    ).body as RequestDto;

    const accepted = (
      await auth(request(server).post(`/v1/requests/${sent.id}/accept`), host.token).expect(200)
    ).body as RequestAcceptedDto;

    const fetched = (
      await auth(request(server).get(`/v1/groups/${accepted.group.id}`), sender.token).expect(200)
    ).body as GroupDto;
    expect(fetched.id).toBe(accepted.group.id);
    expect(fetched.status).toBe('host_needed');
    expect(fetched.hostId).toBeNull();
    // Both intents stay live with the group id while it has room (ADR 0033 #4).
    const live = await intents
      .find({ _id: { $in: [senderIntent.id, hostIntent.id] } })
      .lean<Intent[]>()
      .exec();
    expect(live.map((i) => [i.status, i.groupId?.toHexString()])).toEqual([
      ['active', accepted.group.id],
      ['active', accepted.group.id],
    ]);

    const adminToken = identity.idToken(ADMIN_UID, {
      email: 'admin@example.com',
      emailVerified: true,
      admin: true,
    });
    await auth(
      request(server).post(`/v1/dev/groups/${accepted.group.id}/close`),
      adminToken,
    ).expect(204);

    const [senderDoc, hostDoc, hostIntentDoc, senderIntentDoc, groupDoc] = await Promise.all([
      users.findById(sender.userId).lean<User>().exec(),
      users.findById(host.userId).lean<User>().exec(),
      intents.findById(hostIntent.id).lean<Intent>().exec(),
      intents.findById(senderIntent.id).lean<Intent>().exec(),
      groups.findById(accepted.group.id).lean<Group>().exec(),
    ]);
    expect(senderDoc?.activeGroupId).toBeNull();
    expect(hostDoc?.activeGroupId).toBeNull();
    expect(hostIntentDoc?.status).not.toBe('active');
    expect(senderIntentDoc?.status).not.toBe('active');
    expect(groupDoc).toBeNull();
  });
});

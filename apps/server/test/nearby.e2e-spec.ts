import { type INestApplication } from '@nestjs/common';
import { getModelToken } from '@nestjs/mongoose';
import { Test } from '@nestjs/testing';
import { type Model } from 'mongoose';
import request from 'supertest';
import type { App } from 'supertest/types';

import { AppModule } from '../src/app.module';
import { configureApp } from '../src/common/http/configure-app';
import { IDENTITY_VERIFIER } from '../src/firebase/identity-verifier';
import { INTENT_MODEL, type Intent } from '../src/intents/intent.schema';
import type { NearbyResponseDto } from '../src/nearby/nearby.mapper';
import { USER_MODEL, type User } from '../src/users/user.schema';
import { FAKE_APP_CHECK_TOKEN, FakeIdentityVerifier } from './support/fake-identity-verifier';
import { onboard } from './support/onboard';

const ORIGIN = { lat: 28.6331, lng: 77.4465 };
/** ~33 m north of ORIGIN after 4-decimal coordinate rounding. */
const NEAR_30M = { lat: 28.6334, lng: 77.4465 };
/** ~78 m north of ORIGIN after 4-decimal coordinate rounding. */
const FAR_70M = { lat: 28.6338, lng: 77.4465 };
// ~44 m north of ORIGIN.
const FAR_45M = { lat: 28.6335, lng: 77.4465 };

function expectNoLocationSecrets(body: unknown): void {
  const serialized = JSON.stringify(body);
  expect(serialized).not.toContain('"location"');
  expect(serialized).not.toContain('"coordinates"');
  expect(serialized).not.toContain('"rawDistanceM"');
}

describe('GET /v1/nearby (e2e)', () => {
  const identity = new FakeIdentityVerifier();
  let app: INestApplication;
  let server: App;
  let users: Model<User>;
  let intents: Model<Intent>;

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
    intents = app.get<Model<Intent>>(getModelToken(INTENT_MODEL));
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

  async function createUser(uid: string, name: string): Promise<string> {
    const token = identity.idToken(uid, { email: `${uid}@example.com`, emailVerified: true });
    await auth(request(server).post('/v1/auth/session'), token).expect(201);
    await onboard(server, token, name);
    return token;
  }

  async function postIntent(
    token: string,
    overrides: {
      readonly platform?: 'blinkit' | 'zepto';
      readonly cartValueInr?: number;
      readonly freeDeliveryGapInr?: number;
      readonly radiusM?: 50 | 100 | 200 | 500;
      readonly location?: { readonly lat: number; readonly lng: number };
    } = {},
  ): Promise<void> {
    await auth(request(server).post('/v1/intents'), token)
      .send({
        platform: overrides.platform ?? 'blinkit',
        cartValueInr: overrides.cartValueInr ?? 34,
        freeDeliveryGapInr: overrides.freeDeliveryGapInr ?? 165,
        radiusM: overrides.radiusM ?? 50,
        location: overrides.location ?? ORIGIN,
        landmark: 'Block C lobby',
      })
      .expect(201);
  }

  it('rejects unauthenticated requests with 401', async () => {
    await request(server).get('/v1/nearby').expect(401);
  });

  it('returns INTENT_REQUIRED (409) when the viewer has no active intent', async () => {
    const token = await createUser('nearby-no-intent', 'Asha');
    const res = await auth(request(server).get('/v1/nearby'), token).expect(409);
    expect(res.body).toMatchObject({
      error: { code: 'INTENT_REQUIRED' },
    });
  });

  it('shows two users ~30 m apart to each other without leaking location or rawDistanceM', async () => {
    const tokenA = await createUser('nearby-a', 'Asha');
    const tokenB = await createUser('nearby-b', 'Neha');

    await postIntent(tokenA, {
      platform: 'blinkit',
      cartValueInr: 80,
      freeDeliveryGapInr: 119,
      radiusM: 50,
      location: ORIGIN,
    });
    await postIntent(tokenB, {
      platform: 'blinkit',
      cartValueInr: 140,
      freeDeliveryGapInr: 59,
      radiusM: 50,
      location: NEAR_30M,
    });

    const resA = await auth(request(server).get('/v1/nearby'), tokenA).expect(200);
    expectNoLocationSecrets(resA.body);
    const bodyA = resA.body as NearbyResponseDto;
    expect(bodyA.pendingOutgoing).toBe(0);
    expect(bodyA.myIntent.cartValueInr).toBe(80);
    expect(bodyA.myIntent.freeDeliveryGapInr).toBe(119);
    expect(bodyA.items).toHaveLength(1);
    expect(bodyA.items[0]).toMatchObject({
      kind: 'person',
      user: { name: 'Neha', verifiedCircleName: null },
      platform: 'blinkit',
      cartValueInr: 140,
      freeDeliveryGapInr: 59,
      closesMyGap: true,
      circleName: null,
      groupId: null,
      memberCount: null,
      memberFirstNames: [],
      hasHost: false,
    });
    expect(bodyA.items[0]?.distanceM).toBeGreaterThanOrEqual(5);
    expect(bodyA.items[0]?.distanceM).toBeLessThanOrEqual(50);

    const resB = await auth(request(server).get('/v1/nearby'), tokenB).expect(200);
    expectNoLocationSecrets(resB.body);
    const bodyB = resB.body as NearbyResponseDto;
    expect(bodyB.items).toHaveLength(1);
    expect(bodyB.items[0]?.user?.name).toBe('Asha');
    expect(bodyB.items[0]?.freeDeliveryGapInr).toBe(119);
    // Asha's ₹80 cart covers Neha's ₹59 gap.
    expect(bodyB.items[0]?.closesMyGap).toBe(true);
  });

  it('shows only the same platform, best fit (cart ≥ my gap) first', async () => {
    const tokenA = await createUser('nearby-plat-a', 'Asha');
    const tokenB = await createUser('nearby-plat-b', 'Neha');
    const tokenC = await createUser('nearby-plat-c', 'Riya');
    const tokenD = await createUser('nearby-plat-d', 'Kunal');

    await postIntent(tokenA, { cartValueInr: 80, freeDeliveryGapInr: 100, location: ORIGIN });
    // Closer, but cannot close my ₹100 gap.
    await postIntent(tokenB, { cartValueInr: 40, location: NEAR_30M });
    // Farther (still in 50 m), closes my gap.
    await postIntent(tokenC, { cartValueInr: 150, radiusM: 100, location: FAR_45M });
    // Different platform: never shown.
    await postIntent(tokenD, { platform: 'zepto', location: NEAR_30M });

    const res = await auth(request(server).get('/v1/nearby'), tokenA).expect(200);
    const items = (res.body as NearbyResponseDto).items;
    expect(items.map((i) => i.user?.name)).toEqual(['Riya', 'Neha']);
    expect(items.map((i) => i.closesMyGap)).toEqual([true, false]);
  });

  it('hides two users ~70 m apart when radius is 50 m', async () => {
    const tokenA = await createUser('nearby-far-a', 'Asha');
    const tokenB = await createUser('nearby-far-b', 'Neha');

    await postIntent(tokenA, { radiusM: 50, location: ORIGIN });
    await postIntent(tokenB, { radiusM: 50, location: FAR_70M });

    const resA = await auth(request(server).get('/v1/nearby'), tokenA).expect(200);
    expectNoLocationSecrets(resA.body);
    expect((resA.body as NearbyResponseDto).items).toHaveLength(0);

    const resB = await auth(request(server).get('/v1/nearby'), tokenB).expect(200);
    expectNoLocationSecrets(resB.body);
    expect((resB.body as NearbyResponseDto).items).toHaveLength(0);
  });

  it('respects the limit query parameter and rejects invalid query params', async () => {
    const tokenA = await createUser('nearby-lim-a', 'Asha');
    const tokenB = await createUser('nearby-lim-b', 'Neha');
    const tokenC = await createUser('nearby-lim-c', 'Riya');

    await postIntent(tokenA, { radiusM: 50, location: ORIGIN });
    await postIntent(tokenB, { radiusM: 50, location: NEAR_30M });
    await postIntent(tokenC, { radiusM: 50, location: NEAR_30M });

    const limited = await auth(request(server).get('/v1/nearby?limit=1'), tokenA).expect(200);
    expect((limited.body as NearbyResponseDto).items).toHaveLength(1);

    await auth(request(server).get('/v1/nearby?limit=0'), tokenA).expect(400);
    await auth(request(server).get('/v1/nearby?limit=51'), tokenA).expect(400);
    await auth(request(server).get('/v1/nearby?unknown=1'), tokenA).expect(400);
  });
});

import { type INestApplication } from '@nestjs/common';
import { getModelToken } from '@nestjs/mongoose';
import { Test } from '@nestjs/testing';
import { Types, type Model } from 'mongoose';
import request from 'supertest';
import type { App } from 'supertest/types';

import { AppModule } from '../src/app.module';
import { configureApp } from '../src/common/http/configure-app';
import { IDENTITY_VERIFIER } from '../src/firebase/identity-verifier';
import { INTENT_LIFETIME_MS, INTENT_MODEL, type Intent } from '../src/intents/intent.schema';
import type { IntentDto } from '../src/intents/intents.dto';
import { USER_MODEL, type User } from '../src/users/user.schema';
import { FAKE_APP_CHECK_TOKEN, FakeIdentityVerifier } from './support/fake-identity-verifier';
import { onboard } from './support/onboard';

function expectNoCoordinates(body: unknown): void {
  const serialized = JSON.stringify(body);
  expect(serialized).not.toContain('"location"');
  expect(serialized).not.toContain('"coordinates"');
}

describe('Intents endpoints (e2e)', () => {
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

  afterAll(async () => {
    await app.close();
  });

  function auth(req: request.Test, token: string): request.Test {
    return req
      .set('Authorization', `Bearer ${token}`)
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN);
  }

  async function createUser(uid: string, email: string): Promise<string> {
    const token = identity.idToken(uid, { email, emailVerified: true });
    await auth(request(server).post('/v1/auth/session'), token).expect(201);
    await onboard(server, token);
    return token;
  }

  it('rejects unauthenticated requests with 401', async () => {
    const fakeId = new Types.ObjectId().toString();
    await request(server).post('/v1/intents').send({}).expect(401);
    await request(server).get('/v1/intents/me').expect(401);
    await request(server).patch(`/v1/intents/${fakeId}`).send({ radiusM: 100 }).expect(401);
    await request(server).delete(`/v1/intents/${fakeId}`).expect(401);
    await request(server).post(`/v1/intents/${fakeId}/renew`).expect(401);
  });

  it('blocks posting and nearby until legal terms are accepted and the profile is complete', async () => {
    const uid = 'gate-user';
    const token = identity.idToken(uid, { email: `${uid}@example.com`, emailVerified: true });
    await auth(request(server).post('/v1/auth/session'), token).expect(201);
    const body = {
      mode: 'need_item',
      platform: 'blinkit',
      itemName: 'Milk',
      amountInr: 34,
      radiusM: 50,
      location: { lat: 28.633149, lng: 77.446551 },
    };
    const codeOf = (res: request.Response): string =>
      (res.body as { error: { code: string } }).error.code;

    const noLegal = await auth(request(server).post('/v1/intents'), token).send(body).expect(403);
    expect(codeOf(noLegal)).toBe('LEGAL_ACCEPTANCE_REQUIRED');
    const nearbyNoLegal = await auth(request(server).get('/v1/nearby'), token).expect(403);
    expect(codeOf(nearbyNoLegal)).toBe('LEGAL_ACCEPTANCE_REQUIRED');

    await onboard(server, token);
    await users.updateOne({ firebaseUid: uid }, { $unset: { name: 1 } });
    const noProfile = await auth(request(server).post('/v1/intents'), token).send(body).expect(403);
    expect(codeOf(noProfile)).toBe('ONBOARDING_INCOMPLETE');

    await auth(request(server).get('/v1/intents/me'), token).expect(204);
  });

  it('returns 204 on GET /v1/intents/me when user has no active intent', async () => {
    const token = await createUser('intent-empty', 'intent-empty@example.com');
    const res = await auth(request(server).get('/v1/intents/me'), token).expect(204);
    expect(res.text).toBe('');
  });

  it('supports create, get mine, patch, renew, and stop lifecycle without leaking coordinates', async () => {
    const token = await createUser('intent-owner', 'intent-owner@example.com');
    const otherToken = await createUser('intent-other', 'intent-other@example.com');

    // Create
    const createRes = await auth(request(server).post('/v1/intents'), token)
      .send({
        mode: 'need_item',
        platform: 'blinkit',
        itemName: '  Amul milk 500 ml  ',
        amountInr: 34,
        freeDeliveryThresholdInr: 199,
        deliveryFeeInr: 30,
        radiusM: 50,
        location: { lat: 28.633149, lng: 77.446551 },
        landmark: '  Block C lobby  ',
      })
      .expect(201);

    expectNoCoordinates(createRes.body);
    const created = createRes.body as IntentDto;
    const storedBefore = (await intents.findById(created.id).lean<Intent>().exec())?.location
      ?.coordinates;
    expect(created.mode).toBe('need_item');
    expect(created.platform).toBe('blinkit');
    expect(created.itemName).toBe('Amul milk 500 ml');
    expect(created.amountInr).toBe(34);
    expect(created.freeDeliveryThresholdInr).toBe(199);
    expect(created.deliveryFeeInr).toBe(30);
    expect(created.radiusM).toBe(50);
    expect(created.landmark).toBe('Block C lobby');
    expect(created.status).toBe('active');
    expect(created.renewCount).toBe(0);

    const createdMs = new Date(created.createdAt).getTime();
    const expiresMs = new Date(created.expiresAt).getTime();
    expect(expiresMs - createdMs).toBeGreaterThanOrEqual(INTENT_LIFETIME_MS - 5000);
    expect(expiresMs - createdMs).toBeLessThanOrEqual(INTENT_LIFETIME_MS + 5000);

    const storedAfterCreate = await intents.findById(created.id).lean<Intent>().exec();
    expect(storedAfterCreate?.location?.coordinates).toEqual([77.4466, 28.6331]);

    // Second create while active -> INTENT_ALREADY_ACTIVE (409)
    const dupRes = await auth(request(server).post('/v1/intents'), token)
      .send({
        mode: 'ordering',
        platform: 'zepto',
        itemName: 'Bread',
        amountInr: 45,
        radiusM: 100,
        location: { lat: 28.63, lng: 77.44 },
      })
      .expect(409);
    expect((dupRes.body as { error: { code: string } }).error.code).toBe('INTENT_ALREADY_ACTIVE');

    // GET /v1/intents/me -> 200
    const meRes = await auth(request(server).get('/v1/intents/me'), token).expect(200);
    expectNoCoordinates(meRes.body);
    expect((meRes.body as IntentDto).id).toBe(created.id);

    // Non-owner PATCH / DELETE / renew -> NOT_FOUND (404)
    const nonOwnerPatch = await auth(request(server).patch(`/v1/intents/${created.id}`), otherToken)
      .send({ radiusM: 100 })
      .expect(404);
    expect((nonOwnerPatch.body as { error: { code: string } }).error.code).toBe('NOT_FOUND');

    const nonOwnerRenew = await auth(
      request(server).post(`/v1/intents/${created.id}/renew`),
      otherToken,
    ).expect(404);
    expect((nonOwnerRenew.body as { error: { code: string } }).error.code).toBe('NOT_FOUND');

    const nonOwnerDelete = await auth(
      request(server).delete(`/v1/intents/${created.id}`),
      otherToken,
    ).expect(404);
    expect((nonOwnerDelete.body as { error: { code: string } }).error.code).toBe('NOT_FOUND');

    // Empty PATCH -> VALIDATION_FAILED (400)
    const emptyPatch = await auth(request(server).patch(`/v1/intents/${created.id}`), token)
      .send({})
      .expect(400);
    expect((emptyPatch.body as { error: { code: string } }).error.code).toBe('VALIDATION_FAILED');

    // Moving the location within 60 s of posting -> THROTTLED (429, ADR 0031 #13), nothing written
    const movedTooSoon = await auth(request(server).patch(`/v1/intents/${created.id}`), token)
      .send({ location: { lat: 28.64004, lng: 77.45006 } })
      .expect(429);
    const throttled = movedTooSoon.body as {
      error: { code: string; details: { retryAfterS: number } };
    };
    expect(throttled.error.code).toBe('THROTTLED');
    expect(throttled.error.details.retryAfterS).toBeGreaterThan(0);

    // Valid PATCH without a location -> 200
    const patchRes = await auth(request(server).patch(`/v1/intents/${created.id}`), token)
      .send({
        itemName: 'Amul milk 1 L',
        amountInr: 68,
        radiusM: 200,
        freeDeliveryThresholdInr: null,
        deliveryFeeInr: null,
      })
      .expect(200);

    expectNoCoordinates(patchRes.body);
    const patched = patchRes.body as IntentDto;
    expect(patched.itemName).toBe('Amul milk 1 L');
    expect(patched.amountInr).toBe(68);
    expect(patched.radiusM).toBe(200);
    expect(patched.freeDeliveryThresholdInr).toBeNull();
    expect(patched.deliveryFeeInr).toBeNull();

    const storedAfterPatch = await intents.findById(created.id).lean<Intent>().exec();
    expect(storedAfterPatch?.location?.coordinates).toEqual(storedBefore);

    // Renew -> 200
    const renewRes = await auth(
      request(server).post(`/v1/intents/${created.id}/renew`),
      token,
    ).expect(200);
    expectNoCoordinates(renewRes.body);
    const renewed = renewRes.body as IntentDto;
    expect(renewed.renewCount).toBe(1);
    expect(new Date(renewed.expiresAt).getTime()).toBeGreaterThanOrEqual(expiresMs);

    // Stop (DELETE) -> 204
    await auth(request(server).delete(`/v1/intents/${created.id}`), token).expect(204);

    const storedAfterStop = await intents.findById(created.id).lean<Intent>().exec();
    expect(storedAfterStop?.status).toBe('cancelled');
    expect(storedAfterStop?.location).toBeUndefined();
    expect(storedAfterStop?.expiresAt.getTime()).toBeLessThanOrEqual(Date.now());

    // GET /v1/intents/me -> 204 after stop
    await auth(request(server).get('/v1/intents/me'), token).expect(204);

    // Renew / PATCH / DELETE on stopped intent -> INTENT_NOT_ACTIVE (409)
    const renewStopped = await auth(
      request(server).post(`/v1/intents/${created.id}/renew`),
      token,
    ).expect(409);
    expect((renewStopped.body as { error: { code: string } }).error.code).toBe('INTENT_NOT_ACTIVE');

    const patchStopped = await auth(request(server).patch(`/v1/intents/${created.id}`), token)
      .send({ radiusM: 500 })
      .expect(409);
    expect((patchStopped.body as { error: { code: string } }).error.code).toBe('INTENT_NOT_ACTIVE');

    const deleteStopped = await auth(
      request(server).delete(`/v1/intents/${created.id}`),
      token,
    ).expect(409);
    expect((deleteStopped.body as { error: { code: string } }).error.code).toBe(
      'INTENT_NOT_ACTIVE',
    );
  });

  it('rejects create with ALREADY_IN_GROUP when user has activeGroupId', async () => {
    const token = await createUser('intent-grouped', 'intent-grouped@example.com');
    await users.updateOne(
      { firebaseUid: 'intent-grouped' },
      { $set: { activeGroupId: new Types.ObjectId() } },
    );

    const res = await auth(request(server).post('/v1/intents'), token)
      .send({
        mode: 'need_item',
        platform: 'blinkit',
        itemName: 'Eggs',
        amountInr: 70,
        radiusM: 50,
        location: { lat: 28.6331, lng: 77.4465 },
      })
      .expect(409);

    expect((res.body as { error: { code: string } }).error.code).toBe('ALREADY_IN_GROUP');
  });

  it('expires stale active intents before creating a new intent (returns 201)', async () => {
    const token = await createUser('intent-stale-active', 'intent-stale-active@example.com');
    const user = await users.findOne({ firebaseUid: 'intent-stale-active' }).lean<User>().exec();
    expect(user).not.toBeNull();
    if (user === null) {
      throw new Error('Expected user to exist');
    }

    // Insert an already-expired doc that still has status: 'active' (unswept by job):
    // IntentsRepository.expireStale closes it so the partial unique index does not block creation.
    const stale = await intents.create({
      userId: user._id,
      mode: 'need_item',
      platform: 'blinkit',
      itemName: 'Old milk',
      amountInr: 30,
      radiusM: 50,
      location: { type: 'Point', coordinates: [77.4465, 28.6331] },
      status: 'active',
      renewCount: 0,
      expiresAt: new Date(Date.now() - 60_000),
    });

    const res = await auth(request(server).post('/v1/intents'), token)
      .send({
        mode: 'need_item',
        platform: 'blinkit',
        itemName: 'Fresh milk',
        amountInr: 34,
        radiusM: 50,
        location: { lat: 28.6331, lng: 77.4465 },
      })
      .expect(201);

    expectNoCoordinates(res.body);
    expect((res.body as IntentDto).itemName).toBe('Fresh milk');

    const updatedStale = await intents.findById(stale._id).lean<Intent>().exec();
    expect(updatedStale?.status).toBe('expired');
    expect(updatedStale?.location).toBeUndefined();
  });

  it('returns VALIDATION_FAILED on invalid radiusM or malformed intentId', async () => {
    const token = await createUser('intent-val', 'intent-val@example.com');

    const badRadius = await auth(request(server).post('/v1/intents'), token)
      .send({
        mode: 'need_item',
        platform: 'blinkit',
        itemName: 'Milk',
        amountInr: 34,
        radiusM: 150,
        location: { lat: 28.6331, lng: 77.4465 },
      })
      .expect(400);
    expect((badRadius.body as { error: { code: string } }).error.code).toBe('VALIDATION_FAILED');

    const badId = await auth(request(server).patch('/v1/intents/not-an-object-id'), token)
      .send({ radiusM: 100 })
      .expect(400);
    expect((badId.body as { error: { code: string } }).error.code).toBe('VALIDATION_FAILED');
  });
});

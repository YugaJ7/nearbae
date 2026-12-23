import type { INestApplication } from '@nestjs/common';
import { getModelToken } from '@nestjs/mongoose';
import { Test } from '@nestjs/testing';
import type { Model } from 'mongoose';
import request from 'supertest';
import type { App } from 'supertest/types';

import { AppModule } from '../src/app.module';
import { configureApp } from '../src/common/http/configure-app';
import { DEVICE_MODEL, type Device } from '../src/devices/device.schema';
import { FIREBASE_MESSAGING } from '../src/firebase/firebase-admin.module';
import { IDENTITY_VERIFIER } from '../src/firebase/identity-verifier';
import { USER_MODEL, type User } from '../src/users/user.schema';
import { FAKE_APP_CHECK_TOKEN, FakeIdentityVerifier } from './support/fake-identity-verifier';
import { FakeMessaging } from './support/fake-messaging';

const SESSION = '/v1/auth/session';
const DEVICES = '/v1/me/devices';
const DEVICES_UNREGISTER = '/v1/me/devices/unregister';

describe('Devices endpoints (e2e)', () => {
  const identity = new FakeIdentityVerifier();
  const messaging = new FakeMessaging();
  let app: INestApplication;
  let server: App;
  let devices: Model<Device>;
  let users: Model<User>;

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({
      imports: [AppModule],
    })
      .overrideProvider(IDENTITY_VERIFIER)
      .useValue(identity)
      .overrideProvider(FIREBASE_MESSAGING)
      .useValue(messaging)
      .compile();
    app = moduleRef.createNestApplication({ logger: false });
    configureApp(app);
    await app.init();

    server = app.getHttpServer() as App;
    devices = app.get<Model<Device>>(getModelToken(DEVICE_MODEL));
    users = app.get<Model<User>>(getModelToken(USER_MODEL));
  });

  afterAll(async () => {
    await app.close();
  });

  async function createSessionUser(uid: string): Promise<{ token: string; user: User }> {
    const token = identity.idToken(uid);
    await request(server)
      .post(SESSION)
      .set('Authorization', `Bearer ${token}`)
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN)
      .expect(201);
    const user = await users.findOne({ firebaseUid: uid }).lean<User>().exec();
    if (user === null) {
      throw new Error(`Expected user for ${uid}`);
    }
    return { token, user };
  }

  function registerDevice(token: string, body: Record<string, unknown>): request.Test {
    return request(server)
      .post(DEVICES)
      .set('Authorization', `Bearer ${token}`)
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN)
      .send(body);
  }

  function unregisterDevice(token: string, body: Record<string, unknown>): request.Test {
    return request(server)
      .post(DEVICES_UNREGISTER)
      .set('Authorization', `Bearer ${token}`)
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN)
      .send(body);
  }

  it('POST /v1/me/devices registers a device token and returns 204', async () => {
    const { token, user } = await createSessionUser('dev-register-1');

    await registerDevice(token, {
      token: 'fcm-device-1',
      platform: 'android',
      appVersion: '1.0.0',
    }).expect(204);

    const saved = await devices.findOne({ token: 'fcm-device-1' }).lean<Device>().exec();
    expect(saved).not.toBeNull();
    expect(saved?.userId.equals(user._id)).toBe(true);
    expect(saved?.platform).toBe('android');
    expect(saved?.appVersion).toBe('1.0.0');
  });

  it('re-registering an existing token from another user reassigns it', async () => {
    const first = await createSessionUser('dev-reassign-1');
    const second = await createSessionUser('dev-reassign-2');

    await registerDevice(first.token, {
      token: 'fcm-shared-token',
      platform: 'android',
      appVersion: '1.0.0',
    }).expect(204);

    await registerDevice(second.token, {
      token: 'fcm-shared-token',
      platform: 'ios',
      appVersion: '1.1.0',
    }).expect(204);

    const rows = await devices.find({ token: 'fcm-shared-token' }).lean<Device[]>().exec();
    expect(rows).toHaveLength(1);
    expect(rows[0]?.userId.equals(second.user._id)).toBe(true);
    expect(rows[0]?.platform).toBe('ios');
    expect(rows[0]?.appVersion).toBe('1.1.0');
  });

  it('POST /v1/me/devices/unregister removes own token (204) and succeeds even if missing', async () => {
    const { token } = await createSessionUser('dev-unreg-own');

    await registerDevice(token, {
      token: 'fcm-own-token',
      platform: 'android',
      appVersion: '1.0.0',
    }).expect(204);

    await unregisterDevice(token, { token: 'fcm-own-token' }).expect(204);
    await expect(devices.findOne({ token: 'fcm-own-token' }).lean().exec()).resolves.toBeNull();

    await unregisterDevice(token, { token: 'fcm-own-token' }).expect(204);
  });

  it('cannot unregister another user token', async () => {
    const owner = await createSessionUser('dev-owner');
    const other = await createSessionUser('dev-other');

    await registerDevice(owner.token, {
      token: 'fcm-owner-token',
      platform: 'android',
      appVersion: '1.0.0',
    }).expect(204);

    await unregisterDevice(other.token, { token: 'fcm-owner-token' }).expect(204);

    const stillThere = await devices.findOne({ token: 'fcm-owner-token' }).lean<Device>().exec();
    expect(stillThere).not.toBeNull();
    expect(stillThere?.userId.equals(owner.user._id)).toBe(true);
  });

  it('returns 400 VALIDATION_FAILED for invalid payloads', async () => {
    const { token } = await createSessionUser('dev-validation');

    const badReg = await registerDevice(token, {
      token: '',
      platform: 'desktop',
      appVersion: 'not-semver',
    }).expect(400);
    expect(badReg.body).toMatchObject({ error: { code: 'VALIDATION_FAILED' } });

    const extraField = await registerDevice(token, {
      token: 'fcm-extra',
      platform: 'android',
      appVersion: '1.0.0',
      extra: 'nope',
    }).expect(400);
    expect(extraField.body).toMatchObject({ error: { code: 'VALIDATION_FAILED' } });

    const badUnreg = await unregisterDevice(token, { token: '' }).expect(400);
    expect(badUnreg.body).toMatchObject({ error: { code: 'VALIDATION_FAILED' } });
  });

  it('returns 401 UNAUTHENTICATED when unauthenticated or revoked', async () => {
    await request(server)
      .post(DEVICES)
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN)
      .send({ token: 'fcm-unauth', platform: 'android', appVersion: '1.0.0' })
      .expect(401);

    await request(server)
      .post(DEVICES_UNREGISTER)
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN)
      .send({ token: 'fcm-unauth' })
      .expect(401);

    const uid = 'dev-revoked';
    const { token } = await createSessionUser(uid);
    identity.revoke(uid);

    await registerDevice(token, {
      token: 'fcm-revoked',
      platform: 'android',
      appVersion: '1.0.0',
    }).expect(401);
    expect(identity.calls.at(-1)).toEqual({ token, checkRevoked: true });
  });
});

import type { INestApplication } from '@nestjs/common';
import { getModelToken } from '@nestjs/mongoose';
import type { Model } from 'mongoose';
import request from 'supertest';
import type { App } from 'supertest/types';

import type { LegalCurrentDto } from '../src/app-config/app-config.dto';
import type { SessionResponseDto } from '../src/session/session.dto';
import type { MeDto } from '../src/users/me.dto';
import { USER_MODEL, type User } from '../src/users/user.schema';
import { FAKE_APP_CHECK_TOKEN, FakeIdentityVerifier } from './support/fake-identity-verifier';
import { createTestApp } from './support/test-app';

const ME = '/v1/me';
const LEGAL_CURRENT = '/v1/legal/current';
const LEGAL_ACCEPTANCE = '/v1/me/legal-acceptance';
const SESSION = '/v1/auth/session';

describe('Me profile endpoints (e2e)', () => {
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

  function getMe(token: string): request.Test {
    return request(server)
      .get(ME)
      .set('Authorization', `Bearer ${token}`)
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN);
  }

  function patchMe(token: string, body: Record<string, unknown>): request.Test {
    return request(server)
      .patch(ME)
      .set('Authorization', `Bearer ${token}`)
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN)
      .send(body);
  }

  async function createOnboardedUser(uid: string, email?: string): Promise<string> {
    const token = identity.idToken(uid, { email });
    await startSession(token).expect(201);
    const current = (await request(server).get(LEGAL_CURRENT).expect(200)).body as LegalCurrentDto;
    await request(server)
      .post(LEGAL_ACCEPTANCE)
      .set('Authorization', `Bearer ${token}`)
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN)
      .send({
        termsVersion: current.termsVersion,
        privacyVersion: current.privacyVersion,
        ageConfirmed: true,
      })
      .expect(200);
    return token;
  }

  it('GET /v1/me returns 200 Me with lowercased email, name null, and no firebaseUid', async () => {
    const token = await createOnboardedUser('me-get-ok', 'MeUser@ABES.ac.in');
    const res = await getMe(token).expect(200);
    const body = res.body as MeDto & Record<string, unknown>;

    expect(body.email).toBe('meuser@abes.ac.in');
    expect(body.name).toBeNull();
    expect(body.firebaseUid).toBeUndefined();
  });

  it('write routes check revocation; GET /v1/me does not (ADR 0025 rule 2)', async () => {
    const uid = 'me-revoked';
    const token = await createOnboardedUser(uid);
    identity.revoke(uid);

    await getMe(token).expect(200);
    expect(identity.calls.at(-1)).toEqual({ token, checkRevoked: false });

    const patched = await patchMe(token, { name: 'Asha' }).expect(401);
    expect(patched.body).toMatchObject({ error: { code: 'UNAUTHENTICATED' } });
    expect(identity.calls.at(-1)).toEqual({ token, checkRevoked: true });

    const accepted = await request(server)
      .post(LEGAL_ACCEPTANCE)
      .set('Authorization', `Bearer ${token}`)
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN)
      .send({ termsVersion: 'x', privacyVersion: 'x', ageConfirmed: true })
      .expect(401);
    expect(accepted.body).toMatchObject({ error: { code: 'UNAUTHENTICATED' } });
    expect(identity.calls.at(-1)).toEqual({ token, checkRevoked: true });
  });

  it('GET /v1/me returns 401 session_required when token has no session yet', async () => {
    const token = identity.idToken('me-no-session');
    const res = await getMe(token).expect(401);
    expect(res.body).toMatchObject({
      error: { code: 'UNAUTHENTICATED', details: { reason: 'session_required' } },
    });
  });

  it('GET /v1/me returns 403 ACCOUNT_SUSPENDED for a suspended user', async () => {
    const uid = 'me-suspended';
    const token = await createOnboardedUser(uid);
    await users.updateOne({ firebaseUid: uid }, { status: 'suspended' });

    const res = await getMe(token).expect(403);
    expect(res.body).toMatchObject({ error: { code: 'ACCOUNT_SUSPENDED' } });
  });

  it('GET /v1/me returns 426 UPDATE_REQUIRED with outdated X-App-Version', async () => {
    const token = identity.idToken('me-old-app');
    const res = await getMe(token).set('X-App-Version', '0.0.0').expect(426);
    expect(res.body).toMatchObject({ error: { code: 'UPDATE_REQUIRED' } });
  });

  it('PATCH /v1/me updates profile, trims name, clears needsOnboarding.profile, and persists to GET /v1/me', async () => {
    const token = await createOnboardedUser('me-patch-full');

    const patchRes = await patchMe(token, {
      name: '  Aditi ',
      avatar: { type: 'initial', value: 'teal' },
      gender: 'female',
      upiId: 'aditi@okicici',
    }).expect(200);
    const updated = patchRes.body as MeDto & Record<string, unknown>;
    expect(updated.name).toBe('Aditi');
    expect(updated.avatar).toEqual({ type: 'initial', value: 'teal' });
    expect(updated.gender).toBe('female');
    expect(updated.upiId).toBe('aditi@okicici');
    expect(updated.firebaseUid).toBeUndefined();

    const fetched = (await getMe(token).expect(200)).body as MeDto;
    expect(fetched).toEqual(updated);

    const sessionRes = await startSession(token).expect(200);
    expect((sessionRes.body as SessionResponseDto).needsOnboarding.profile).toBe(false);
  });

  it('PATCH /v1/me with upiId: null removes it from response and MongoDB', async () => {
    const uid = 'me-clear-upi';
    const token = await createOnboardedUser(uid);
    await patchMe(token, { upiId: 'aditi@okicici' }).expect(200);

    const res = await patchMe(token, { upiId: null }).expect(200);
    expect((res.body as MeDto).upiId).toBeNull();

    const doc = await users.findOne({ firebaseUid: uid }).lean<User>().exec();
    expect(doc).not.toBeNull();
    expect('upiId' in (doc as unknown as Record<string, unknown>)).toBe(false);
  });

  it('PATCH /v1/me updates gender without side effects on settings', async () => {
    const uid = 'me-gender-update';
    const token = await createOnboardedUser(uid);
    const before = (await getMe(token).expect(200)).body as MeDto;

    const res = await patchMe(token, { gender: 'male' }).expect(200);
    const after = res.body as MeDto;
    expect(after.gender).toBe('male');
    expect(after.settings).toEqual(before.settings);
  });

  it('PATCH /v1/me returns 400 VALIDATION_FAILED for empty, blank name, preset avatar, or unknown field', async () => {
    const token = await createOnboardedUser('me-validation');

    const empty = await patchMe(token, {}).expect(400);
    expect(empty.body).toMatchObject({ error: { code: 'VALIDATION_FAILED' } });

    const blankName = await patchMe(token, { name: '   ' }).expect(400);
    expect(blankName.body).toMatchObject({ error: { code: 'VALIDATION_FAILED' } });

    const preset = await patchMe(token, { avatar: { type: 'preset', value: 'fox' } }).expect(400);
    expect(preset.body).toMatchObject({ error: { code: 'VALIDATION_FAILED' } });

    const unknown = await patchMe(token, { email: 'x@y.z' }).expect(400);
    expect(unknown.body).toMatchObject({ error: { code: 'VALIDATION_FAILED' } });
  });

  it('PATCH /v1/me returns 400 INVALID_UPI_ID for malformed UPI ID', async () => {
    const token = await createOnboardedUser('me-bad-upi');
    const res = await patchMe(token, { upiId: 'not-a-upi' }).expect(400);
    expect(res.body).toMatchObject({ error: { code: 'INVALID_UPI_ID' } });
  });

  it('registers getMe and updateMe operationIds in Swagger /docs-json', async () => {
    const res = await request(server).get('/docs-json').expect(200);
    const doc = res.body as {
      paths?: Record<string, Record<string, { operationId?: string }>>;
    };
    expect(doc.paths?.['/v1/me']?.get?.operationId).toBe('getMe');
    expect(doc.paths?.['/v1/me']?.patch?.operationId).toBe('updateMe');
  });
  describe('legal acceptance gate (ADR 0028 item 5)', () => {
    it('403 LEGAL_ACCEPTANCE_REQUIRED on PATCH before acceptance; GET still works', async () => {
      const token = identity.idToken('me-gate-none');
      await startSession(token).expect(201);

      const res = await patchMe(token, { gender: 'female', upiId: 'gate@okicici' }).expect(403);
      expect(res.body).toMatchObject({ error: { code: 'LEGAL_ACCEPTANCE_REQUIRED' } });
      const stored = await users.findOne({ firebaseUid: 'me-gate-none' }).lean<User>().exec();
      expect(stored?.gender).toBeUndefined();
      expect(stored?.upiId).toBeUndefined();

      await getMe(token).expect(200);
    });

    it('403 again after the terms version moves past the accepted one', async () => {
      const token = await createOnboardedUser('me-gate-old');
      await users.updateOne({ firebaseUid: 'me-gate-old' }, { 'legal.termsVersion': '0.9' });

      const res = await patchMe(token, { name: 'Aditi' }).expect(403);
      expect(res.body).toMatchObject({ error: { code: 'LEGAL_ACCEPTANCE_REQUIRED' } });
    });
  });
});

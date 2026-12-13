import type { INestApplication } from '@nestjs/common';
import { getModelToken } from '@nestjs/mongoose';
import type { Model } from 'mongoose';
import request from 'supertest';
import type { App } from 'supertest/types';

import type { AppConfigDto, LegalCurrentDto } from '../src/app-config/app-config.dto';
import type { SessionResponseDto } from '../src/session/session.dto';
import type { MeDto } from '../src/users/me.dto';
import { USER_MODEL, type User } from '../src/users/user.schema';
import { FAKE_APP_CHECK_TOKEN, FakeIdentityVerifier } from './support/fake-identity-verifier';
import { createTestApp } from './support/test-app';

const LEGAL_CURRENT = '/v1/legal/current';
const LEGAL_ACCEPTANCE = '/v1/me/legal-acceptance';
const SESSION = '/v1/auth/session';

describe('Legal endpoints (e2e)', () => {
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

  function postAccept(token: string, body: Record<string, unknown>): request.Test {
    return request(server)
      .post(LEGAL_ACCEPTANCE)
      .set('Authorization', `Bearer ${token}`)
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN)
      .send(body);
  }

  it('GET /v1/legal/current returns 200 without auth or App Check and matches /v1/app/config legal', async () => {
    const configRes = await request(server).get('/v1/app/config').expect(200);
    const config = configRes.body as AppConfigDto;

    const legalRes = await request(server).get(LEGAL_CURRENT).expect(200);
    const legal = legalRes.body as LegalCurrentDto;

    expect(legal).toEqual(config.legal);
    expect(Object.keys(legal).sort()).toEqual([
      'deleteAccountUrl',
      'privacyUrl',
      'privacyVersion',
      'termsUrl',
      'termsVersion',
    ]);
    expect(legal.termsUrl.startsWith(config.webBaseUrl)).toBe(true);
    expect(legal.privacyUrl.startsWith(config.webBaseUrl)).toBe(true);
    expect(legal.deleteAccountUrl.startsWith(config.webBaseUrl)).toBe(true);
  });

  it('GET /v1/legal/current allows outdated X-App-Version', async () => {
    await request(server).get(LEGAL_CURRENT).set('X-App-Version', '0.0.0').expect(200);
  });

  it('records legal acceptance, clears needsOnboarding.legal, and is idempotent on repeat', async () => {
    const token = identity.idToken('legal-accept-flow');
    const session1 = await startSession(token).expect(201);
    expect((session1.body as SessionResponseDto).needsOnboarding.legal).toBe(true);

    const current = (await request(server).get(LEGAL_CURRENT).expect(200)).body as LegalCurrentDto;
    const acceptRes = await postAccept(token, {
      termsVersion: current.termsVersion,
      privacyVersion: current.privacyVersion,
      ageConfirmed: true,
    }).expect(200);
    const me = acceptRes.body as MeDto;
    expect(me.legal?.termsVersion).toBe(current.termsVersion);
    expect(me.legal?.privacyVersion).toBe(current.privacyVersion);
    expect(me.legal?.acceptedAt).toBeDefined();
    expect(me.legal?.ageConfirmedAt).toBe(me.legal?.acceptedAt);

    const session2 = await startSession(token).expect(200);
    expect((session2.body as SessionResponseDto).needsOnboarding.legal).toBe(false);

    const repeatRes = await postAccept(token, {
      termsVersion: current.termsVersion,
      privacyVersion: current.privacyVersion,
      ageConfirmed: true,
    }).expect(200);
    expect((repeatRes.body as MeDto).legal?.acceptedAt).toBe(me.legal?.acceptedAt);
  });

  it('validates ageConfirmed, DTO fields, and current versions', async () => {
    const token = identity.idToken('legal-validation');
    await startSession(token).expect(201);
    const current = (await request(server).get(LEGAL_CURRENT).expect(200)).body as LegalCurrentDto;

    const ageFalse = await postAccept(token, {
      termsVersion: current.termsVersion,
      privacyVersion: current.privacyVersion,
      ageConfirmed: false,
    }).expect(400);
    expect(ageFalse.body).toMatchObject({ error: { code: 'AGE_CONFIRMATION_REQUIRED' } });

    const missingAge = await postAccept(token, {
      termsVersion: current.termsVersion,
      privacyVersion: current.privacyVersion,
    }).expect(400);
    expect(missingAge.body).toMatchObject({ error: { code: 'VALIDATION_FAILED' } });

    const extraField = await postAccept(token, {
      termsVersion: current.termsVersion,
      privacyVersion: current.privacyVersion,
      ageConfirmed: true,
      extra: 'nope',
    }).expect(400);
    expect(extraField.body).toMatchObject({ error: { code: 'VALIDATION_FAILED' } });

    const outdated = await postAccept(token, {
      termsVersion: '0.9',
      privacyVersion: current.privacyVersion,
      ageConfirmed: true,
    }).expect(409);
    expect(outdated.body).toMatchObject({
      error: {
        code: 'LEGAL_VERSION_OUTDATED',
        details: {
          termsVersion: current.termsVersion,
          privacyVersion: current.privacyVersion,
        },
      },
    });
  });

  it('401 session_required when signed-in token has no session yet', async () => {
    const token = identity.idToken('legal-no-session');
    const res = await postAccept(token, {
      termsVersion: '1.0',
      privacyVersion: '1.0',
      ageConfirmed: true,
    }).expect(401);
    expect(res.body).toMatchObject({
      error: { code: 'UNAUTHENTICATED', details: { reason: 'session_required' } },
    });
  });

  it('403 ACCOUNT_SUSPENDED for a suspended user', async () => {
    const uid = 'legal-suspended';
    const token = identity.idToken(uid);
    await startSession(token).expect(201);
    await users.updateOne({ firebaseUid: uid }, { status: 'suspended' });

    const res = await postAccept(token, {
      termsVersion: '1.0',
      privacyVersion: '1.0',
      ageConfirmed: true,
    }).expect(403);
    expect(res.body).toMatchObject({ error: { code: 'ACCOUNT_SUSPENDED' } });
  });

  it('426 UPDATE_REQUIRED on POST /v1/me/legal-acceptance with outdated X-App-Version', async () => {
    const token = identity.idToken('legal-old-app');
    const res = await postAccept(token, {
      termsVersion: '1.0',
      privacyVersion: '1.0',
      ageConfirmed: true,
    })
      .set('X-App-Version', '0.0.0')
      .expect(426);
    expect(res.body).toMatchObject({ error: { code: 'UPDATE_REQUIRED' } });
  });

  it('registers getCurrentLegal and acceptLegal operationIds in Swagger /docs-json', async () => {
    const res = await request(server).get('/docs-json').expect(200);
    const doc = res.body as {
      paths?: Record<string, Record<string, { operationId?: string }>>;
    };
    expect(doc.paths?.['/v1/legal/current']?.get?.operationId).toBe('getCurrentLegal');
    expect(doc.paths?.['/v1/me/legal-acceptance']?.post?.operationId).toBe('acceptLegal');
  });
});

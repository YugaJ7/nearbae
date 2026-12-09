import { Controller, Delete, Get, type INestApplication } from '@nestjs/common';
import request from 'supertest';
import type { App } from 'supertest/types';

import { CheckRevoked, CurrentIdentity } from '../src/auth/auth.decorators';
import type { VerifiedIdentity } from '../src/firebase/identity-verifier';
import { FAKE_APP_CHECK_TOKEN, FakeIdentityVerifier } from './support/fake-identity-verifier';
import { createTestApp } from './support/test-app';

/** Test-only routes behind the global guards. */
@Controller('guard-probe')
class GuardProbeController {
  @Get()
  whoAmI(@CurrentIdentity() identity: VerifiedIdentity): { uid: string } {
    return { uid: identity.uid };
  }

  @Delete()
  @CheckRevoked()
  sensitive(@CurrentIdentity() identity: VerifiedIdentity): { uid: string } {
    return { uid: identity.uid };
  }
}

describe('global auth guards (e2e)', () => {
  const identity = new FakeIdentityVerifier();
  let app: INestApplication;
  let server: App;

  beforeAll(async () => {
    app = await createTestApp(identity, { controllers: [GuardProbeController] });
    server = app.getHttpServer() as App;
  });

  afterAll(async () => {
    await app.close();
  });

  it('keeps /health and /v1/app/config public', async () => {
    await request(server).get('/health').expect(200);
    await request(server).get('/v1/app/config').expect(200);
  });

  it('401 APP_CHECK_FAILED without an App Check token', async () => {
    const token = identity.idToken('uid-a');
    const res = await request(server)
      .get('/v1/guard-probe')
      .set('Authorization', `Bearer ${token}`)
      .expect(401);
    expect(res.body).toMatchObject({ error: { code: 'APP_CHECK_FAILED' } });
  });

  it('401 UNAUTHENTICATED without an ID token', async () => {
    const res = await request(server)
      .get('/v1/guard-probe')
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN)
      .expect(401);
    expect(res.body).toMatchObject({ error: { code: 'UNAUTHENTICATED' } });
  });

  it('passes the verified identity to the handler', async () => {
    const token = identity.idToken('uid-b');
    const res = await request(server)
      .get('/v1/guard-probe')
      .set('Authorization', `Bearer ${token}`)
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN)
      .expect(200);
    expect(res.body).toEqual({ uid: 'uid-b' });
  });

  it('rejects a revoked token only on @CheckRevoked() routes', async () => {
    const token = identity.idToken('uid-c');
    identity.revoke('uid-c');
    const headers = {
      Authorization: `Bearer ${token}`,
      'X-Firebase-AppCheck': FAKE_APP_CHECK_TOKEN,
    };

    await request(server).get('/v1/guard-probe').set(headers).expect(200);
    const res = await request(server).delete('/v1/guard-probe').set(headers).expect(401);
    expect(res.body).toMatchObject({
      error: { code: 'UNAUTHENTICATED', details: { reason: 'token_revoked' } },
    });
  });

  it('426 UPDATE_REQUIRED below the minimum app version', async () => {
    const token = identity.idToken('uid-d');
    const res = await request(server)
      .get('/v1/guard-probe')
      .set('Authorization', `Bearer ${token}`)
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN)
      .set('X-App-Version', '0.0.1')
      .expect(426);
    expect(res.body).toMatchObject({ error: { code: 'UPDATE_REQUIRED' } });
  });
});

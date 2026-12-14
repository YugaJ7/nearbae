import type { INestApplication } from '@nestjs/common';
import { getModelToken } from '@nestjs/mongoose';
import { Test } from '@nestjs/testing';
import type { Model } from 'mongoose';
import request from 'supertest';
import type { App } from 'supertest/types';

import { ADMIN_UIDS } from '../src/admin/admin.guard';
import { AppModule } from '../src/app.module';
import { CIRCLE_MODEL, type Circle } from '../src/circles/circle.schema';
import type { CircleDetailDto } from '../src/circles/circles.dto';
import { configureApp } from '../src/common/http/configure-app';
import { IDENTITY_VERIFIER } from '../src/firebase/identity-verifier';
import { FAKE_APP_CHECK_TOKEN, FakeIdentityVerifier } from './support/fake-identity-verifier';

const ADMIN_UID = 'platform-admin-1';

describe('PATCH /v1/admin/circles/:circleId (e2e)', () => {
  const identity = new FakeIdentityVerifier();
  let app: INestApplication;
  let server: App;
  let circles: Model<Circle>;
  let circleId: string;

  beforeAll(async () => {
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
    circles = app.get<Model<Circle>>(getModelToken(CIRCLE_MODEL));
    await circles.syncIndexes();

    const creatorToken = identity.idToken('admin-circ-creator', {
      email: 'creator@example.edu',
      emailVerified: true,
    });
    await request(server)
      .post('/v1/auth/session')
      .set('Authorization', `Bearer ${creatorToken}`)
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN)
      .expect(201);

    const created = await request(server)
      .post('/v1/circles')
      .set('Authorization', `Bearer ${creatorToken}`)
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN)
      .send({
        name: 'Admin Test Circle',
        type: 'hostel',
        city: 'Ghaziabad',
        location: { lat: 28.6331, lng: 77.4465 },
        womenOnly: false,
      })
      .expect(201);
    circleId = (created.body as CircleDetailDto).id;
  });

  afterAll(async () => {
    await app.close();
  });

  function patch(id: string, token: string, body: unknown): request.Test {
    return request(server)
      .patch(`/v1/admin/circles/${id}`)
      .set('Authorization', `Bearer ${token}`)
      .set('X-Firebase-AppCheck', FAKE_APP_CHECK_TOKEN)
      .send(body as object);
  }

  it('403 FORBIDDEN when token has no admin claim (even if uid is in ADMIN_UIDS)', async () => {
    const token = identity.idToken(ADMIN_UID, { admin: false });
    const res = await patch(circleId, token, { emailDomains: ['abes.ac.in'] }).expect(403);
    expect(res.body).toMatchObject({ error: { code: 'FORBIDDEN' } });
  });

  it('403 FORBIDDEN when token has admin claim but uid is not in ADMIN_UIDS', async () => {
    const token = identity.idToken('other-admin', { admin: true });
    const res = await patch(circleId, token, { emailDomains: ['abes.ac.in'] }).expect(403);
    expect(res.body).toMatchObject({ error: { code: 'FORBIDDEN' } });
  });

  it.each(['gmail.com', 'yahoo.co.in'])(
    '400 EMAIL_DOMAIN_NOT_ALLOWED for webmail domain %s',
    async (domain) => {
      const token = identity.idToken(ADMIN_UID, { admin: true });
      const res = await patch(circleId, token, { emailDomains: [domain] }).expect(400);
      expect(res.body).toMatchObject({ error: { code: 'EMAIL_DOMAIN_NOT_ALLOWED' } });
    },
  );

  it('200 sets emailDomains (deduped) and returns admin circle detail', async () => {
    const token = identity.idToken(ADMIN_UID, { admin: true });
    const res = await patch(circleId, token, {
      emailDomains: ['admin-circles.edu', 'admin-circles.edu', 'iitd.ac.in'],
    }).expect(200);
    const body = res.body as CircleDetailDto;
    expect(body.id).toBe(circleId);
    expect(body.emailDomains).toEqual(['admin-circles.edu', 'iitd.ac.in']);
    expect(body.inviteCode).toBeDefined();
  });

  it('404 NOT_FOUND for unknown circleId', async () => {
    const token = identity.idToken(ADMIN_UID, { admin: true });
    const res = await patch('000000000000000000000000', token, {
      emailDomains: ['abes.ac.in'],
    }).expect(404);
    expect(res.body).toMatchObject({ error: { code: 'NOT_FOUND' } });
  });

  it('401 UNAUTHENTICATED for a revoked admin token (@CheckRevoked)', async () => {
    const revokedUid = 'revoked-admin';
    const token = identity.idToken(revokedUid, { admin: true });
    identity.revoke(revokedUid);
    const res = await patch(circleId, token, { emailDomains: ['abes.ac.in'] }).expect(401);
    expect(res.body).toMatchObject({
      error: { code: 'UNAUTHENTICATED', details: { reason: 'token_revoked' } },
    });
    expect(identity.calls.at(-1)).toEqual({ token, checkRevoked: true });
  });
});

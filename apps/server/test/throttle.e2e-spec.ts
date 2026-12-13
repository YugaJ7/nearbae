import type { INestApplication } from '@nestjs/common';
import request from 'supertest';
import type { App } from 'supertest/types';

import { FakeIdentityVerifier } from './support/fake-identity-verifier';
import { createTestApp } from './support/test-app';

const IP_LIMIT_PER_MINUTE = 120;

describe('throttler (e2e)', () => {
  let app: INestApplication;
  let server: App;

  beforeAll(async () => {
    app = await createTestApp(new FakeIdentityVerifier());
    server = app.getHttpServer() as App;
  });

  afterAll(async () => {
    await app.close();
  });

  it('returns 429 THROTTLED with Retry-After after exceeding the per-IP limit on a public route', async () => {
    for (let i = 0; i < IP_LIMIT_PER_MINUTE; i++) {
      await request(server).get('/v1/app/config').expect(200);
    }

    const res = await request(server).get('/v1/app/config').expect(429);
    expect(res.body).toMatchObject({ error: { code: 'THROTTLED' } });
    const retryAfter = res.headers['retry-after'];
    expect(retryAfter).toBeDefined();
    expect(Number(retryAfter)).toBeGreaterThan(0);
  });
});

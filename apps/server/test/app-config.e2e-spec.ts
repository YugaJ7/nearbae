import type { INestApplication } from '@nestjs/common';
import request from 'supertest';
import type { App } from 'supertest/types';

import { createTestApp } from './support/test-app';

const SEMVER = /^\d+\.\d+\.\d+$/;
const PLATFORM_KEYS = [
  'androidPackage',
  'enabled',
  'freeDeliveryThresholdInr',
  'id',
  'label',
  'smallCartFeeInr',
];

describe('GET /v1/app/config (e2e)', () => {
  let app: INestApplication;
  let server: App;

  beforeAll(async () => {
    app = await createTestApp();
    server = app.getHttpServer() as App;
  });

  afterAll(async () => {
    await app.close();
  });

  it('returns the AppConfig shape from openapi.yaml', async () => {
    const res = await request(server).get('/v1/app/config').expect(200);
    const body = res.body as Record<string, unknown>;

    expect(Object.keys(body).sort()).toEqual([
      'defaultFeeSavedInr',
      'featureFlags',
      'latestVersion',
      'legal',
      'minSupportedVersion',
      'platforms',
      'webBaseUrl',
    ]);
    expect(body).toMatchObject({
      minSupportedVersion: { android: expect.stringMatching(SEMVER) as unknown },
      latestVersion: { android: expect.stringMatching(SEMVER) as unknown },
      featureFlags: {},
      defaultFeeSavedInr: 30,
      webBaseUrl: 'https://nearbae-in.web.app',
      legal: {
        termsVersion: '1.0',
        privacyVersion: '1.0',
        termsUrl: 'https://nearbae-in.web.app/terms',
        privacyUrl: 'https://nearbae-in.web.app/privacy',
        deleteAccountUrl: 'https://nearbae-in.web.app/delete-account',
      },
    });

    const platforms = body.platforms as Record<string, unknown>[];
    expect(platforms.length).toBeGreaterThan(0);
    for (const platform of platforms) {
      expect(Object.keys(platform).sort()).toEqual(PLATFORM_KEYS);
      expect(Number.isInteger(platform.freeDeliveryThresholdInr)).toBe(true);
      expect(Number.isInteger(platform.smallCartFeeInr)).toBe(true);
    }
    expect(res.headers['x-request-id']).toEqual(expect.any(String));
  });

  it('is only served under /v1', async () => {
    await request(server).get('/app/config').expect(404);
  });

  it('rejects other methods with the error envelope', async () => {
    const res = await request(server).post('/v1/app/config').send({}).expect(404);
    expect(res.body).toMatchObject({ error: { code: 'NOT_FOUND' } });
  });

  it('serves Swagger JSON outside production', async () => {
    const res = await request(server).get('/docs-json').expect(200);
    const doc = res.body as { paths: Record<string, unknown> };
    expect(Object.keys(doc.paths)).toEqual(expect.arrayContaining(['/health', '/v1/app/config']));
  });
});

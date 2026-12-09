import type { INestApplication } from '@nestjs/common';
import { getConnectionToken } from '@nestjs/mongoose';
import type { Connection } from 'mongoose';
import request from 'supertest';
import type { App } from 'supertest/types';

import { ShutdownState } from '../src/health/shutdown-state';
import { createTestApp } from './support/test-app';

describe('GET /health (e2e)', () => {
  let app: INestApplication;
  let server: App;

  beforeAll(async () => {
    app = await createTestApp();
    server = app.getHttpServer() as App;
  });

  afterAll(async () => {
    await app.close();
  });

  it('returns 200 with db up and no /v1 prefix', async () => {
    const res = await request(server).get('/health').expect(200);

    expect(res.body).toEqual({
      status: 'ok',
      version: expect.stringMatching(/^\d+\.\d+\.\d+/) as unknown,
      uptimeS: expect.any(Number) as unknown,
      db: 'up',
    });
    expect(res.headers['x-request-id']).toEqual(expect.any(String));
  });

  it('is not served under /v1', async () => {
    await request(server).get('/v1/health').expect(404);
  });

  it('echoes a well-formed X-Request-Id and replaces a malformed one', async () => {
    const echoed = await request(server).get('/health').set('X-Request-Id', 'abc-12345-xyz');
    expect(echoed.headers['x-request-id']).toBe('abc-12345-xyz');

    const replaced = await request(server).get('/health').set('X-Request-Id', 'bad id!');
    expect(replaced.headers['x-request-id']).not.toBe('bad id!');
    expect(replaced.headers['x-request-id']).toMatch(/^[0-9a-f-]{36}$/);
  });

  it('returns the error envelope for an unknown route', async () => {
    const res = await request(server).get('/v1/does-not-exist').expect(404);

    expect(res.body).toEqual({
      error: { code: 'NOT_FOUND', message: expect.any(String) as unknown, details: {} },
    });
    expect(res.headers['x-request-id']).toEqual(expect.any(String));
  });

  it('sets security headers (helmet)', async () => {
    const res = await request(server).get('/health');
    expect(res.headers['x-content-type-options']).toBe('nosniff');
  });

  it('reports db down after the Mongoose connection closes', async () => {
    await app.get<Connection>(getConnectionToken()).close();

    const res = await request(server).get('/health').expect(200);
    expect(res.body).toMatchObject({ status: 'ok', db: 'down' });
  });

  it('returns 503 SERVICE_UNAVAILABLE while shutting down', async () => {
    app.get(ShutdownState).markShuttingDown();

    const res = await request(server).get('/health').expect(503);
    expect(res.body).toEqual({
      error: { code: 'SERVICE_UNAVAILABLE', message: 'Shutting down', details: {} },
    });
  });
});

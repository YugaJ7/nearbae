import type { IncomingMessage, ServerResponse } from 'node:http';

import { REQUEST_ID_HEADER } from '../http/request-id';
import { buildLoggerParams, pathOf, REDACTED_PATHS } from './logger.config';

interface PinoHttpShape {
  level: string;
  transport: unknown;
  redact: { paths: string[]; censor: string };
  genReqId: (req: IncomingMessage, res: ServerResponse) => string;
  customProps: () => Record<string, unknown>;
  serializers: {
    req: (req: { id?: unknown; method?: string; url?: string }) => Record<string, unknown>;
    res: (res: { statusCode?: number }) => Record<string, unknown>;
  };
}

function getPinoHttp(env: {
  NODE_ENV: 'development' | 'production' | 'test';
  LOG_LEVEL: 'info' | 'debug';
}): PinoHttpShape {
  return buildLoggerParams(env).pinoHttp as unknown as PinoHttpShape;
}

describe('buildLoggerParams', () => {
  it('redacts sensitive headers and sets level without transport in production', () => {
    const pinoHttp = getPinoHttp({ NODE_ENV: 'production', LOG_LEVEL: 'info' });

    expect(pinoHttp.level).toBe('info');
    expect(pinoHttp.transport).toBeUndefined();
    expect(pinoHttp.redact).toEqual({ paths: REDACTED_PATHS, censor: '[redacted]' });
    expect(pinoHttp.customProps()).toEqual({ service: 'nearbae-api' });
  });

  it('builds config safely in development mode', () => {
    const pinoHttp = getPinoHttp({ NODE_ENV: 'development', LOG_LEVEL: 'debug' });
    expect(pinoHttp.level).toBe('debug');
  });

  it('generates and echoes X-Request-Id header', () => {
    const pinoHttp = getPinoHttp({ NODE_ENV: 'test', LOG_LEVEL: 'info' });
    const setHeader = jest.fn();
    const req = {
      headers: { [REQUEST_ID_HEADER.toLowerCase()]: 'req-abc-123' },
    } as unknown as IncomingMessage;
    const res = { setHeader } as unknown as ServerResponse;

    const id = pinoHttp.genReqId(req, res);
    expect(id).toBe('req-abc-123');
    expect(setHeader).toHaveBeenCalledWith(REQUEST_ID_HEADER, 'req-abc-123');
  });

  it('strips query strings in req serializer and keeps only statusCode in res serializer', () => {
    const pinoHttp = getPinoHttp({ NODE_ENV: 'test', LOG_LEVEL: 'info' });

    expect(
      pinoHttp.serializers.req({ id: '1', method: 'GET', url: '/v1/me?lat=12.34&lng=56.78' }),
    ).toEqual({ id: '1', method: 'GET', path: '/v1/me' });
    expect(pinoHttp.serializers.req({ id: '2', method: 'GET', url: undefined })).toEqual({
      id: '2',
      method: 'GET',
      path: '',
    });
    expect(pinoHttp.serializers.res({ statusCode: 200 })).toEqual({ statusCode: 200 });
  });
});

describe('pathOf', () => {
  it('drops the query string and masks invite codes', () => {
    expect(pathOf('/v1/circles?near=28.6,77.4')).toBe('/v1/circles');
    expect(pathOf('/v1/circle-invites/7KQ2M9XR')).toBe('/v1/circle-invites/***');
    expect(pathOf('/v1/circle-invites/7KQ2M9XR?x=1')).toBe('/v1/circle-invites/***');
    expect(pathOf(undefined)).toBe('');
  });
});

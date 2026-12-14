import type { IncomingMessage, ServerResponse } from 'node:http';

import type { Params } from 'nestjs-pino';
import type { TransportSingleOptions } from 'pino';

import type { Env } from '../../config/env.validation';
import { REQUEST_ID_HEADER, resolveRequestId } from '../http/request-id';

/** Headers that carry credentials; never logged even if a serializer changes later. */
export const REDACTED_PATHS = [
  'req.headers.authorization',
  'req.headers.cookie',
  'req.headers["x-firebase-appcheck"]',
  'res.headers["set-cookie"]',
];

function prettyTransport(env: Pick<Env, 'NODE_ENV'>): TransportSingleOptions | undefined {
  if (env.NODE_ENV !== 'development') {
    return undefined;
  }
  try {
    require.resolve('pino-pretty');
    return { target: 'pino-pretty', options: { singleLine: true } };
  } catch {
    return undefined;
  }
}

/**
 * Path only: query strings may carry coordinates or other PII (CLAUDE.md privacy rule). Invite codes in
 * `/circle-invites/<code>` are join credentials, so that segment is masked.
 */
export function pathOf(url: string | undefined): string {
  const path = (url ?? '').split('?')[0] ?? '';
  return path.replace(/(\/circle-invites\/)[^/]+/, '$1***');
}

/**
 * nestjs-pino options: JSON logs (pretty only in development when pino-pretty is installed),
 * a sanitized `X-Request-Id` echoed on every response, and no IPs, headers or bodies in logs.
 */
export function buildLoggerParams(env: Pick<Env, 'NODE_ENV' | 'LOG_LEVEL'>): Params {
  return {
    pinoHttp: {
      level: env.LOG_LEVEL,
      transport: prettyTransport(env),
      redact: { paths: REDACTED_PATHS, censor: '[redacted]' },
      genReqId: (req: IncomingMessage, res: ServerResponse) => {
        const id = resolveRequestId(req.headers[REQUEST_ID_HEADER.toLowerCase()]);
        res.setHeader(REQUEST_ID_HEADER, id);
        return id;
      },
      customProps: () => ({ service: 'nearbae-api' }),
      serializers: {
        req: (req: { id?: unknown; method?: string; url?: string }) => ({
          id: req.id,
          method: req.method,
          path: pathOf(req.url),
        }),
        res: (res: { statusCode?: number }) => ({ statusCode: res.statusCode }),
      },
    },
  };
}

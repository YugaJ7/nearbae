import { randomUUID } from 'node:crypto';

export const REQUEST_ID_HEADER = 'X-Request-Id';

/** Accept client ids that are safe to log and echo; anything else is replaced. */
const SAFE_REQUEST_ID = /^[A-Za-z0-9-]{8,64}$/;

/** Returns the incoming `X-Request-Id` if well-formed, otherwise a fresh UUID v4. */
export function resolveRequestId(incoming: string | readonly string[] | undefined): string {
  const candidate = typeof incoming === 'string' ? incoming : incoming?.[0];
  return candidate !== undefined && SAFE_REQUEST_ID.test(candidate) ? candidate : randomUUID();
}

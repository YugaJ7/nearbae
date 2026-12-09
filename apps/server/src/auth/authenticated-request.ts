import type { Request } from 'express';

import type { VerifiedIdentity } from '../firebase/identity-verifier';

/** Express request after `FirebaseAuthGuard`: `auth` is set on every non-public route. */
export interface AuthenticatedRequest extends Request {
  auth?: VerifiedIdentity;
}

/** Header names are lowercased by Node; an array value means a duplicated header → rejected. */
export function singleHeader(
  headers: Readonly<Record<string, string | string[] | undefined>>,
  name: string,
): string | undefined {
  const value = headers[name];
  return typeof value === 'string' && value.length > 0 ? value : undefined;
}

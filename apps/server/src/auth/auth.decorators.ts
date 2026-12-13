import {
  createParamDecorator,
  type ExecutionContext,
  HttpStatus,
  SetMetadata,
} from '@nestjs/common';

import { AppException } from '../common/errors/app-exception';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import type { AuthenticatedRequest } from './authenticated-request';

export const IS_PUBLIC = 'nearbae:isPublic';
export const CHECK_REVOKED = 'nearbae:checkRevoked';
export const ALLOW_OUTDATED_APP = 'nearbae:allowOutdatedApp';

/** No ID token and no App Check token (OpenAPI `security: []`). */
export const Public = (): MethodDecorator & ClassDecorator => SetMetadata(IS_PUBLIC, true);

/** Verify the ID token with `checkRevoked = true` (ADR 0025 rule 2). */
export const CheckRevoked = (): MethodDecorator & ClassDecorator =>
  SetMetadata(CHECK_REVOKED, true);

/** Still served below `minSupportedVersion` (SPEC §6.2: app config, legal, account deletion). */
export const AllowOutdatedApp = (): MethodDecorator & ClassDecorator =>
  SetMetadata(ALLOW_OUTDATED_APP, true);

/** The caller verified by `FirebaseAuthGuard`. Only valid on non-public routes. */
export const CurrentIdentity = createParamDecorator(
  (_data: unknown, context: ExecutionContext): VerifiedIdentity => {
    const identity = context.switchToHttp().getRequest<AuthenticatedRequest>().auth;
    if (identity === undefined) {
      // A @Public() route asked for an identity: a programming error, never a client error.
      throw new AppException(
        'INTERNAL_ERROR',
        'No verified identity on this route',
        HttpStatus.INTERNAL_SERVER_ERROR,
      );
    }
    return identity;
  },
);

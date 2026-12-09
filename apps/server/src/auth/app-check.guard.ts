import {
  type CanActivate,
  type ExecutionContext,
  HttpStatus,
  Inject,
  Injectable,
} from '@nestjs/common';
import { Reflector } from '@nestjs/core';

import { AppException } from '../common/errors/app-exception';
import { IDENTITY_VERIFIER, type IdentityVerifier } from '../firebase/identity-verifier';
import { IS_PUBLIC } from './auth.decorators';
import { type AuthenticatedRequest, singleHeader } from './authenticated-request';

export const APP_CHECK_HEADER = 'x-firebase-appcheck';
export const APP_CHECK_ENFORCE = Symbol('APP_CHECK_ENFORCE');

/**
 * Requires a valid `X-Firebase-AppCheck` token on every non-public route. `enforce = false` is only
 * possible in local development: env validation refuses it elsewhere (ADR 0025 rule 1).
 */
@Injectable()
export class AppCheckGuard implements CanActivate {
  constructor(
    private readonly reflector: Reflector,
    @Inject(IDENTITY_VERIFIER) private readonly verifier: IdentityVerifier,
    @Inject(APP_CHECK_ENFORCE) private readonly enforce: boolean,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    if (!this.enforce) {
      return true;
    }
    const targets = [context.getHandler(), context.getClass()];
    if (this.reflector.getAllAndOverride<boolean | undefined>(IS_PUBLIC, targets) === true) {
      return true;
    }
    const request = context.switchToHttp().getRequest<AuthenticatedRequest>();
    const token = singleHeader(request.headers, APP_CHECK_HEADER);
    if (token === undefined) {
      throw new AppException(
        'APP_CHECK_FAILED',
        'Missing App Check token',
        HttpStatus.UNAUTHORIZED,
      );
    }
    await this.verifier.verifyAppCheckToken(token);
    return true;
  }
}

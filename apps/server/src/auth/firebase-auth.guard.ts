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
import { CHECK_REVOKED, IS_PUBLIC } from './auth.decorators';
import { type AuthenticatedRequest, singleHeader } from './authenticated-request';

const BEARER = /^Bearer (\S+)$/;

/** Verifies `Authorization: Bearer <Firebase ID token>` on every route not marked `@Public()`. */
@Injectable()
export class FirebaseAuthGuard implements CanActivate {
  constructor(
    private readonly reflector: Reflector,
    @Inject(IDENTITY_VERIFIER) private readonly verifier: IdentityVerifier,
  ) {}

  async canActivate(context: ExecutionContext): Promise<boolean> {
    const targets = [context.getHandler(), context.getClass()];
    if (this.reflector.getAllAndOverride<boolean | undefined>(IS_PUBLIC, targets) === true) {
      return true;
    }
    const request = context.switchToHttp().getRequest<AuthenticatedRequest>();
    const token = BEARER.exec(singleHeader(request.headers, 'authorization') ?? '')?.[1];
    if (token === undefined) {
      throw new AppException('UNAUTHENTICATED', 'Missing bearer token', HttpStatus.UNAUTHORIZED, {
        reason: 'token_missing',
      });
    }
    const checkRevoked =
      this.reflector.getAllAndOverride<boolean | undefined>(CHECK_REVOKED, targets) === true;
    request.auth = await this.verifier.verifyIdToken(token, { checkRevoked });
    return true;
  }
}

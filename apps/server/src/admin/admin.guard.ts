import {
  type CanActivate,
  type ExecutionContext,
  HttpStatus,
  Inject,
  Injectable,
} from '@nestjs/common';

import type { AuthenticatedRequest } from '../auth/authenticated-request';
import { AppException } from '../common/errors/app-exception';

export const ADMIN_UIDS = Symbol('ADMIN_UIDS');

/**
 * Platform admin (ADR 0025 #3): the verified token must carry the `admin` custom claim AND its UID must be listed
 * in the server env `ADMIN_UIDS`. Runs after the global `FirebaseAuthGuard`, which sets `request.auth`.
 */
@Injectable()
export class AdminGuard implements CanActivate {
  constructor(@Inject(ADMIN_UIDS) private readonly adminUids: readonly string[]) {}

  canActivate(context: ExecutionContext): boolean {
    const identity = context.switchToHttp().getRequest<AuthenticatedRequest>().auth;
    if (identity?.adminClaim === true && this.adminUids.includes(identity.uid)) return true;
    throw new AppException('FORBIDDEN', 'Admin only', HttpStatus.FORBIDDEN);
  }
}

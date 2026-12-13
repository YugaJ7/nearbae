import { Injectable } from '@nestjs/common';
import { ThrottlerGuard, type ThrottlerRequest } from '@nestjs/throttler';

import type { AuthenticatedRequest } from '../../auth/authenticated-request';

/** Named throttlers registered in `AppModule` (ADR 0025 rule 5). */
export const IP_THROTTLER = 'default';
export const USER_THROTTLER = 'user';

/** Per-IP limit, runs first, before any token is verified. Ignores the per-user throttler. */
@Injectable()
export class IpThrottlerGuard extends ThrottlerGuard {
  protected override async handleRequest(props: ThrottlerRequest): Promise<boolean> {
    return props.throttler.name === USER_THROTTLER ? true : super.handleRequest(props);
  }
}

/** Per-user limit keyed by Firebase uid, runs after authentication. Skips public routes. */
@Injectable()
export class UserThrottlerGuard extends ThrottlerGuard {
  protected override async handleRequest(props: ThrottlerRequest): Promise<boolean> {
    if (props.throttler.name !== USER_THROTTLER) {
      return true;
    }
    const request = props.context.switchToHttp().getRequest<AuthenticatedRequest>();
    return request.auth === undefined ? true : super.handleRequest(props);
  }

  protected override getTracker(request: Record<string, unknown>): Promise<string> {
    const uid = (request as unknown as AuthenticatedRequest).auth?.uid ?? 'anonymous';
    return Promise.resolve(`uid:${uid}`);
  }
}

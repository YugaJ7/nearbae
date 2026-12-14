import { httpContext } from '../auth/testing/http-context';
import { AppException } from '../common/errors/app-exception';
import { AdminGuard } from './admin.guard';

function expectForbidden(fn: () => boolean): void {
  try {
    fn();
    throw new Error('Expected AdminGuard to throw FORBIDDEN');
  } catch (error: unknown) {
    expect(error).toBeInstanceOf(AppException);
    const appError = error as AppException;
    expect(appError.code).toBe('FORBIDDEN');
    expect(appError.getStatus()).toBe(403);
  }
}

describe('AdminGuard', () => {
  const guard = new AdminGuard(['admin-uid-1', 'admin-uid-2']);

  it('allows requests with adminClaim true and uid in ADMIN_UIDS', () => {
    const ctx = httpContext({
      headers: {},
      auth: {
        uid: 'admin-uid-1',
        email: 'admin@nearbae.in',
        emailVerified: true,
        signInProvider: 'google.com',
        adminClaim: true,
      },
    });
    expect(guard.canActivate(ctx)).toBe(true);
  });

  it('rejects when auth is missing', () => {
    const ctx = httpContext({ headers: {} });
    expectForbidden(() => guard.canActivate(ctx));
  });

  it('rejects when adminClaim is false even if uid is in ADMIN_UIDS', () => {
    const ctx = httpContext({
      headers: {},
      auth: {
        uid: 'admin-uid-1',
        email: 'admin@nearbae.in',
        emailVerified: true,
        signInProvider: 'google.com',
        adminClaim: false,
      },
    });
    expectForbidden(() => guard.canActivate(ctx));
  });

  it('rejects when adminClaim is true but uid is not in ADMIN_UIDS', () => {
    const ctx = httpContext({
      headers: {},
      auth: {
        uid: 'not-listed',
        email: 'other@nearbae.in',
        emailVerified: true,
        signInProvider: 'google.com',
        adminClaim: true,
      },
    });
    expectForbidden(() => guard.canActivate(ctx));
  });

  it('rejects when ADMIN_UIDS is empty', () => {
    const emptyGuard = new AdminGuard([]);
    const ctx = httpContext({
      headers: {},
      auth: {
        uid: 'admin-uid-1',
        email: 'admin@nearbae.in',
        emailVerified: true,
        signInProvider: 'google.com',
        adminClaim: true,
      },
    });
    expectForbidden(() => emptyGuard.canActivate(ctx));
  });
});

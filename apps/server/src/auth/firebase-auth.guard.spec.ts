/* eslint-disable @typescript-eslint/unbound-method -- route methods are only reflection targets, never called */
import { Reflector } from '@nestjs/core';

import { AppException } from '../common/errors/app-exception';
import { FakeIdentityVerifier } from '../../test/support/fake-identity-verifier';
import { CheckRevoked, Public } from './auth.decorators';
import { FirebaseAuthGuard } from './firebase-auth.guard';
import { httpContext, type FakeHttpRequest } from './testing/http-context';

class Routes {
  @Public()
  open(): void {}

  @CheckRevoked()
  sensitive(): void {}

  plain(): void {}
}

const routes = new Routes();

async function expectCode(promise: Promise<unknown>, code: string, status: number): Promise<void> {
  await expect(promise).rejects.toBeInstanceOf(AppException);
  await promise.catch((error: unknown) => {
    const appError = error as AppException;
    expect(appError.code).toBe(code);
    expect(appError.getStatus()).toBe(status);
  });
}

describe('FirebaseAuthGuard', () => {
  let verifier: FakeIdentityVerifier;
  let guard: FirebaseAuthGuard;

  beforeEach(() => {
    verifier = new FakeIdentityVerifier();
    guard = new FirebaseAuthGuard(new Reflector(), verifier);
  });

  it('lets @Public() routes through without a token', async () => {
    const request: FakeHttpRequest = { headers: {} };
    await expect(guard.canActivate(httpContext(request, routes.open))).resolves.toBe(true);
    expect(verifier.calls).toHaveLength(0);
  });

  it('rejects a missing Authorization header with 401 UNAUTHENTICATED', async () => {
    await expectCode(
      guard.canActivate(httpContext({ headers: {} }, routes.plain)),
      'UNAUTHENTICATED',
      401,
    );
  });

  it.each(['Basic abc', 'Bearer', 'Bearer ', 'bearer', 'token abc'])(
    'rejects a malformed Authorization header %p',
    async (header) => {
      await expectCode(
        guard.canActivate(httpContext({ headers: { authorization: header } }, routes.plain)),
        'UNAUTHENTICATED',
        401,
      );
      expect(verifier.calls).toHaveLength(0);
    },
  );

  it('rejects an unknown or expired token with 401 UNAUTHENTICATED', async () => {
    await expectCode(
      guard.canActivate(httpContext({ headers: { authorization: 'Bearer nope' } }, routes.plain)),
      'UNAUTHENTICATED',
      401,
    );
  });

  it('attaches the verified identity to the request', async () => {
    const token = verifier.idToken('uid-1', { email: 'a@b.in' });
    const request: FakeHttpRequest = { headers: { authorization: `Bearer ${token}` } };

    await expect(guard.canActivate(httpContext(request, routes.plain))).resolves.toBe(true);
    expect(request.auth).toMatchObject({ uid: 'uid-1', email: 'a@b.in' });
  });

  it('checks revocation only on @CheckRevoked() routes', async () => {
    const token = verifier.idToken('uid-2');
    verifier.revoke('uid-2');

    await expect(
      guard.canActivate(
        httpContext({ headers: { authorization: `Bearer ${token}` } }, routes.plain),
      ),
    ).resolves.toBe(true);
    await expectCode(
      guard.canActivate(
        httpContext({ headers: { authorization: `Bearer ${token}` } }, routes.sensitive),
      ),
      'UNAUTHENTICATED',
      401,
    );
    expect(verifier.calls.map((call) => call.checkRevoked)).toEqual([false, true]);
  });
});

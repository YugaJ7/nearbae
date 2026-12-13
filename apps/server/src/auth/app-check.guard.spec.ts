/* eslint-disable @typescript-eslint/unbound-method -- route methods are only reflection targets, never called */
import { Reflector } from '@nestjs/core';

import { AppException } from '../common/errors/app-exception';
import {
  FAKE_APP_CHECK_TOKEN,
  FakeIdentityVerifier,
} from '../../test/support/fake-identity-verifier';
import { AppCheckGuard } from './app-check.guard';
import { Public } from './auth.decorators';
import { httpContext } from './testing/http-context';

class Routes {
  @Public()
  open(): void {}

  plain(): void {}
}

const routes = new Routes();

describe('AppCheckGuard', () => {
  const verifier = new FakeIdentityVerifier();

  function guard(enforce: boolean): AppCheckGuard {
    return new AppCheckGuard(new Reflector(), verifier, enforce);
  }

  it('skips @Public() routes', async () => {
    await expect(guard(true).canActivate(httpContext({ headers: {} }, routes.open))).resolves.toBe(
      true,
    );
  });

  it('rejects a missing header with 401 APP_CHECK_FAILED when enforced', async () => {
    const result = guard(true).canActivate(httpContext({ headers: {} }, routes.plain));
    await expect(result).rejects.toBeInstanceOf(AppException);
    await result.catch((error: unknown) => {
      expect((error as AppException).code).toBe('APP_CHECK_FAILED');
      expect((error as AppException).getStatus()).toBe(401);
    });
  });

  it('rejects an invalid token when enforced', async () => {
    const result = guard(true).canActivate(
      httpContext({ headers: { 'x-firebase-appcheck': 'forged' } }, routes.plain),
    );
    await expect(result).rejects.toMatchObject({ code: 'APP_CHECK_FAILED' });
  });

  it('accepts a valid token when enforced', async () => {
    await expect(
      guard(true).canActivate(
        httpContext({ headers: { 'x-firebase-appcheck': FAKE_APP_CHECK_TOKEN } }, routes.plain),
      ),
    ).resolves.toBe(true);
  });

  it('does nothing when not enforced (local development only, ADR 0025)', async () => {
    await expect(
      guard(false).canActivate(httpContext({ headers: {} }, routes.plain)),
    ).resolves.toBe(true);
  });
});

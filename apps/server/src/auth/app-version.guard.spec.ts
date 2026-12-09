/* eslint-disable @typescript-eslint/unbound-method -- route methods are only reflection targets, never called */
import { Reflector } from '@nestjs/core';

import { AllowOutdatedApp } from './auth.decorators';
import { AppVersionGuard, isOlderVersion } from './app-version.guard';
import { httpContext } from './testing/http-context';

class Routes {
  @AllowOutdatedApp()
  exempt(): void {}

  plain(): void {}
}

const routes = new Routes();

describe('isOlderVersion', () => {
  it.each([
    ['0.9.9', '1.0.0', true],
    ['1.0.0', '1.0.0', false],
    ['1.0.1', '1.0.0', false],
    ['1.2.0', '1.10.0', true],
    ['2.0.0', '1.99.99', false],
    ['1.0.0+42', '1.0.0', false],
    ['1.0.0-beta', '1.0.0', false],
  ])('%s older than %s → %s', (version, minimum, expected) => {
    expect(isOlderVersion(version, minimum)).toBe(expected);
  });
});

describe('AppVersionGuard', () => {
  const guard = new AppVersionGuard(new Reflector(), '1.0.0');

  it('allows requests without X-App-Version (web, tools)', () => {
    expect(guard.canActivate(httpContext({ headers: {} }, routes.plain))).toBe(true);
  });

  it('allows a supported version', () => {
    expect(
      guard.canActivate(httpContext({ headers: { 'x-app-version': '1.0.0' } }, routes.plain)),
    ).toBe(true);
  });

  it('returns 426 UPDATE_REQUIRED below the minimum version', () => {
    expect(() =>
      guard.canActivate(httpContext({ headers: { 'x-app-version': '0.9.0' } }, routes.plain)),
    ).toThrow(expect.objectContaining({ code: 'UPDATE_REQUIRED' }) as Error);
  });

  it('ignores an unparseable version rather than locking the client out', () => {
    expect(
      guard.canActivate(httpContext({ headers: { 'x-app-version': 'garbage' } }, routes.plain)),
    ).toBe(true);
  });

  it('lets @AllowOutdatedApp() routes through', () => {
    expect(
      guard.canActivate(httpContext({ headers: { 'x-app-version': '0.1.0' } }, routes.exempt)),
    ).toBe(true);
  });
});

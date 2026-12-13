import { Reflector } from '@nestjs/core';
import {
  ThrottlerGuard,
  type ThrottlerModuleOptions,
  type ThrottlerRequest,
  type ThrottlerStorage,
} from '@nestjs/throttler';

import { httpContext } from '../../auth/testing/http-context';
import {
  IP_THROTTLER,
  IpThrottlerGuard,
  USER_THROTTLER,
  UserThrottlerGuard,
} from './throttler.guards';

class TestIpThrottlerGuard extends IpThrottlerGuard {
  callHandleRequest(props: ThrottlerRequest): Promise<boolean> {
    return this.handleRequest(props);
  }
}

class TestUserThrottlerGuard extends UserThrottlerGuard {
  callHandleRequest(props: ThrottlerRequest): Promise<boolean> {
    return this.handleRequest(props);
  }

  callGetTracker(request: Record<string, unknown>): Promise<string> {
    return this.getTracker(request);
  }
}

function makeRequest(throttlerName: string, auth?: { uid: string }): ThrottlerRequest {
  return {
    context: httpContext({ headers: {}, auth }),
    limit: 60,
    ttl: 60_000,
    throttler: { name: throttlerName, limit: 60, ttl: 60_000 },
    blockDuration: 0,
    getTracker: () => Promise.resolve('tracker'),
    generateKey: () => 'key',
  };
}

function makeGuardDeps(): [ThrottlerModuleOptions, ThrottlerStorage, Reflector] {
  const options: ThrottlerModuleOptions = { throttlers: [] };
  const storage = {
    increment: jest.fn(),
  } as unknown as ThrottlerStorage;
  return [options, storage, new Reflector()];
}

describe('IpThrottlerGuard', () => {
  afterEach(() => {
    jest.restoreAllMocks();
  });

  it('skips the per-user throttler', async () => {
    const spy = jest.spyOn(ThrottlerGuard.prototype, 'handleRequest' as never);
    const guard = new TestIpThrottlerGuard(...makeGuardDeps());

    await expect(guard.callHandleRequest(makeRequest(USER_THROTTLER))).resolves.toBe(true);
    expect(spy).not.toHaveBeenCalled();
  });

  it('delegates the default per-IP throttler to ThrottlerGuard', async () => {
    const spy = jest
      .spyOn(ThrottlerGuard.prototype, 'handleRequest' as never)
      .mockResolvedValue(true as never);
    const guard = new TestIpThrottlerGuard(...makeGuardDeps());
    const props = makeRequest(IP_THROTTLER);

    await expect(guard.callHandleRequest(props)).resolves.toBe(true);
    expect(spy).toHaveBeenCalledWith(props);
  });
});

describe('UserThrottlerGuard', () => {
  afterEach(() => {
    jest.restoreAllMocks();
  });

  it('skips the default per-IP throttler', async () => {
    const spy = jest.spyOn(ThrottlerGuard.prototype, 'handleRequest' as never);
    const guard = new TestUserThrottlerGuard(...makeGuardDeps());

    await expect(
      guard.callHandleRequest(makeRequest(IP_THROTTLER, { uid: 'uid-1' })),
    ).resolves.toBe(true);
    expect(spy).not.toHaveBeenCalled();
  });

  it('skips public (unauthenticated) routes', async () => {
    const spy = jest.spyOn(ThrottlerGuard.prototype, 'handleRequest' as never);
    const guard = new TestUserThrottlerGuard(...makeGuardDeps());

    await expect(guard.callHandleRequest(makeRequest(USER_THROTTLER))).resolves.toBe(true);
    expect(spy).not.toHaveBeenCalled();
  });

  it('delegates authenticated requests on the user throttler', async () => {
    const spy = jest
      .spyOn(ThrottlerGuard.prototype, 'handleRequest' as never)
      .mockResolvedValue(true as never);
    const guard = new TestUserThrottlerGuard(...makeGuardDeps());
    const props = makeRequest(USER_THROTTLER, { uid: 'uid-1' });

    await expect(guard.callHandleRequest(props)).resolves.toBe(true);
    expect(spy).toHaveBeenCalledWith(props);
  });

  it('keys tracker by Firebase uid when authenticated', async () => {
    const guard = new TestUserThrottlerGuard(...makeGuardDeps());

    await expect(guard.callGetTracker({ auth: { uid: 'uid-42' } })).resolves.toBe('uid:uid-42');
  });

  it('falls back to uid:anonymous when auth is missing', async () => {
    const guard = new TestUserThrottlerGuard(...makeGuardDeps());

    await expect(guard.callGetTracker({})).resolves.toBe('uid:anonymous');
  });
});

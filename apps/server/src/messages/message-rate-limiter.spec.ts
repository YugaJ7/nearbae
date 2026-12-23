import { AppException } from '../common/errors/app-exception';
import {
  MESSAGE_RATE_LIMIT,
  MESSAGE_RATE_WINDOW_MS,
  MessageRateLimiter,
} from './message-rate-limiter';

describe('MessageRateLimiter', () => {
  let limiter: MessageRateLimiter;

  beforeEach(() => {
    limiter = new MessageRateLimiter();
  });

  afterEach(() => {
    limiter.onModuleDestroy();
  });

  it('allows up to 20 messages per 60s and throws RATE_LIMITED on the 21st', () => {
    const base = new Date('2026-12-08T10:00:00.000Z');
    for (let i = 0; i < MESSAGE_RATE_LIMIT; i++) {
      limiter.reserve('u1', new Date(base.getTime() + i * 100));
    }

    let caught: unknown;
    try {
      limiter.reserve('u1', new Date(base.getTime() + 10_000));
    } catch (err: unknown) {
      caught = err;
    }

    expect(caught).toBeInstanceOf(AppException);
    const ex = caught as AppException;
    expect(ex.code).toBe('RATE_LIMITED');
    expect(ex.getStatus()).toBe(429);
    expect(ex.details.retryAfterS).toBe(50);
  });

  it('releases a reserved slot when cancelled', () => {
    const base = new Date('2026-12-08T10:00:00.000Z');
    let lastRelease: (() => void) | undefined;
    for (let i = 0; i < MESSAGE_RATE_LIMIT; i++) {
      lastRelease = limiter.reserve('u1', base);
    }
    lastRelease?.();

    expect(() => limiter.reserve('u1', base)).not.toThrow();
  });

  it('allows sending again once the 60s window expires and prunes old entries', () => {
    const base = new Date('2026-12-08T10:00:00.000Z');
    for (let i = 0; i < MESSAGE_RATE_LIMIT; i++) {
      limiter.reserve('u1', base);
    }

    const afterWindow = new Date(base.getTime() + MESSAGE_RATE_WINDOW_MS + 1);
    limiter.prune(afterWindow);
    expect(() => limiter.reserve('u1', afterWindow)).not.toThrow();
  });
});

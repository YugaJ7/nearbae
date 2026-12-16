import { AppException } from '../common/errors/app-exception';
import {
  LOCATION_WRITE_MAX_TRACKED_USERS,
  LOCATION_WRITE_MIN_GAP_MS,
  LOCATION_WRITE_WINDOW_MS,
  LOCATION_WRITES_PER_WINDOW,
  LocationWriteLimiter,
} from './location-write-limiter';

const T0 = new Date('2026-12-14T10:00:00.000Z').getTime();
const at = (ms: number): Date => new Date(T0 + ms);

function retryAfterOf(fn: () => void): number {
  try {
    fn();
  } catch (error: unknown) {
    expect(error).toBeInstanceOf(AppException);
    const app = error as AppException;
    expect(app.code).toBe('THROTTLED');
    expect(app.getStatus()).toBe(429);
    return Number(app.details.retryAfterS);
  }
  throw new Error('expected THROTTLED');
}

describe('LocationWriteLimiter', () => {
  it('allows the first write for a user', () => {
    const limiter = new LocationWriteLimiter();
    expect(() => {
      limiter.assertAllowed('u1', at(0));
    }).not.toThrow();
  });

  it('rejects a second write within 60 s with the remaining wait', () => {
    const limiter = new LocationWriteLimiter();
    limiter.record('u1', at(0));
    expect(
      retryAfterOf(() => {
        limiter.assertAllowed('u1', at(20_000));
      }),
    ).toBe(40);
    expect(() => {
      limiter.assertAllowed('u1', at(LOCATION_WRITE_MIN_GAP_MS));
    }).not.toThrow();
  });

  it('keeps users independent', () => {
    const limiter = new LocationWriteLimiter();
    limiter.record('u1', at(0));
    expect(() => {
      limiter.assertAllowed('u2', at(1_000));
    }).not.toThrow();
  });

  it('caps writes per hour and frees a slot when the oldest leaves the window', () => {
    const limiter = new LocationWriteLimiter();
    for (let i = 0; i < LOCATION_WRITES_PER_WINDOW; i += 1) {
      limiter.record('u1', at(i * LOCATION_WRITE_MIN_GAP_MS));
    }
    const lastMs = (LOCATION_WRITES_PER_WINDOW - 1) * LOCATION_WRITE_MIN_GAP_MS;
    const probe = lastMs + 10 * 60_000;
    expect(
      retryAfterOf(() => {
        limiter.assertAllowed('u1', at(probe));
      }),
    ).toBe((LOCATION_WRITE_WINDOW_MS - probe) / 1000);
    expect(() => {
      limiter.assertAllowed('u1', at(LOCATION_WRITE_WINDOW_MS));
    }).not.toThrow();
  });

  it('forgets the oldest user beyond the memory bound', () => {
    const limiter = new LocationWriteLimiter();
    for (let i = 0; i <= LOCATION_WRITE_MAX_TRACKED_USERS; i += 1) {
      limiter.record(`u${i}`, at(0));
    }
    expect(() => {
      limiter.assertAllowed('u0', at(1_000));
    }).not.toThrow();
    expect(() => {
      limiter.assertAllowed('u1', at(1_000));
    }).toThrow(AppException);
  });

  describe('reserve', () => {
    it('records the write at once, so a second reserve inside the gap is throttled', () => {
      const limiter = new LocationWriteLimiter();
      limiter.reserve('u1', at(0));
      expect(retryAfterOf(() => limiter.reserve('u1', at(0)))).toBeGreaterThan(0);
    });

    it('release() frees the slot so a failed write is not counted', () => {
      const limiter = new LocationWriteLimiter();
      const release = limiter.reserve('u1', at(0));
      release();
      expect(() => limiter.reserve('u1', at(0))).not.toThrow();
    });

    it('release() only removes its own reservation', () => {
      const limiter = new LocationWriteLimiter();
      limiter.reserve('u1', at(0));
      const release = limiter.reserve('u1', at(LOCATION_WRITE_MIN_GAP_MS));
      release();
      // The first reservation still counts: a write 1 ms inside its gap is throttled.
      expect(
        retryAfterOf(() => limiter.reserve('u1', at(LOCATION_WRITE_MIN_GAP_MS - 1))),
      ).toBeGreaterThan(0);
      // The released one does not: a write right after it is allowed.
      expect(() => limiter.reserve('u1', at(LOCATION_WRITE_MIN_GAP_MS))).not.toThrow();
    });

    it('does not throttle other users', () => {
      const limiter = new LocationWriteLimiter();
      limiter.reserve('u1', at(0));
      expect(() => limiter.reserve('u2', at(0))).not.toThrow();
    });
  });
});

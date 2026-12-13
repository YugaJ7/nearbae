import type { Model } from 'mongoose';

import { AppException } from '../../common/errors/app-exception';
import {
  CircleVerificationService,
  MAX_CIRCLES_PER_DAY,
  MAX_INVITE_FAILURES_PER_HOUR,
} from './circle-verification.service';
import { FREE_MAIL_DOMAINS, verifiedInstitutionalDomain } from './email-domain';
import {
  INVITE_CODE_ALPHABET,
  generateInviteCode,
  inviteCodesMatch,
  normalizeInviteCode,
} from './invite-code';
import type { CircleCreation, InviteAttempt } from './verification.schemas';

const HOUR_MS = 3_600_000;

function chain<T>(value: T): { lean: () => unknown; exec: () => Promise<T> } {
  const c = { lean: () => c, exec: () => Promise.resolve(value) };
  return c;
}

/** `failures` = the count stored BEFORE this attempt; `recentCreations` = rows BEFORE this attempt. */
function setup(failures = 0, recentCreations = 0) {
  const attempts = {
    findOneAndUpdate: jest.fn(() => chain({ failures: failures + 1 })),
    updateOne: jest.fn(() => chain({})),
  };
  const creations = {
    create: jest.fn(() => Promise.resolve({ _id: 'attempt-1' })),
    countDocuments: jest.fn(() => chain(recentCreations + 1)),
    deleteOne: jest.fn(() => chain({})),
  };
  const service = new CircleVerificationService(
    attempts as unknown as Model<InviteAttempt>,
    creations as unknown as Model<CircleCreation>,
  );
  return { service, attempts, creations };
}

async function codeOf(p: Promise<void>): Promise<string> {
  try {
    await p;
    return 'OK';
  } catch (e) {
    return e instanceof AppException ? `${e.code}:${e.getStatus()}` : 'OTHER';
  }
}

describe('invite codes', () => {
  it('generates 8 Crockford characters', () => {
    for (let i = 0; i < 200; i += 1) {
      const code = generateInviteCode();
      expect(code).toHaveLength(8);
      expect(Array.from(code).every((ch) => INVITE_CODE_ALPHABET.includes(ch))).toBe(true);
    }
  });

  it.each([
    [' 7kq2-m9xr ', '7KQ2M9XR'],
    ['ikq2m9xo', '1KQ2M9X0'],
    ['LKQ2M9XR', '1KQ2M9XR'],
  ])('normalises %p', (raw, expected) => {
    expect(normalizeInviteCode(raw)).toBe(expected);
  });

  it.each(['7KQ2M9XU', '7KQ2M9X', '7KQ2M9XRR', '', '7KQ2M9X!'])('rejects %p', (raw) => {
    expect(normalizeInviteCode(raw)).toBeNull();
  });

  it('compares exactly', () => {
    expect(inviteCodesMatch('7KQ2M9XR', '7KQ2M9XR')).toBe(true);
    expect(inviteCodesMatch('7KQ2M9XR', '7KQ2M9XS')).toBe(false);
    expect(inviteCodesMatch('7KQ2M9X', '7KQ2M9XR')).toBe(false);
  });
});

describe('verifiedInstitutionalDomain', () => {
  it('returns the lowercased domain of a verified institutional email', () => {
    expect(verifiedInstitutionalDomain(' Riya@ABES.ac.in ', true)).toBe('abes.ac.in');
  });

  it('ignores unverified or missing emails', () => {
    expect(verifiedInstitutionalDomain('riya@abes.ac.in', false)).toBeNull();
    expect(verifiedInstitutionalDomain(null, true)).toBeNull();
    expect(verifiedInstitutionalDomain(undefined, true)).toBeNull();
  });

  it.each([...FREE_MAIL_DOMAINS, 'yahoo.com', 'yahoo.co.in'])('never matches webmail %p', (d) => {
    expect(verifiedInstitutionalDomain(`a@${d}`, true)).toBeNull();
  });

  it.each(['a@b@abes.ac.in', '@abes.ac.in', 'a@', 'a@localhost', 'a@abes..ac.in', 'a@-abes.ac.in'])(
    'rejects malformed %p',
    (e) => {
      expect(verifiedInstitutionalDomain(e, true)).toBeNull();
    },
  );
});

describe('CircleVerificationService', () => {
  const circle = { inviteCode: '7KQ2M9XR' };

  beforeEach(() => {
    jest.useFakeTimers({ now: new Date('2026-12-14T10:20:00Z') });
  });
  afterEach(() => jest.useRealTimers());

  describe('checkInviteCode', () => {
    const refund = { $inc: { failures: -1 } };
    const key = () => ({ userId: 'u1', window: Math.floor(Date.now() / HOUR_MS) });

    it('reserves a slot atomically, then refunds it on a matching code', async () => {
      const { service, attempts } = setup();
      await expect(codeOf(service.checkInviteCode('u1', circle, '7kq2m9xr'))).resolves.toBe('OK');
      const window = Math.floor(Date.now() / HOUR_MS);
      expect(attempts.findOneAndUpdate).toHaveBeenCalledWith(
        { userId: 'u1', window },
        { $inc: { failures: 1 }, $setOnInsert: { expiresAt: new Date((window + 1) * HOUR_MS) } },
        { upsert: true, returnDocument: 'after', lean: true },
      );
      expect(attempts.updateOne).toHaveBeenCalledWith(key(), refund);
    });

    it('keeps the slot and returns 404 CIRCLE_CODE_INVALID on a wrong code', async () => {
      const { service, attempts } = setup(3);
      await expect(codeOf(service.checkInviteCode('u1', circle, '7KQ2M9XS'))).resolves.toBe(
        'CIRCLE_CODE_INVALID:404',
      );
      expect(attempts.updateOne).not.toHaveBeenCalled();
    });

    it('counts an unknown code (no circle) and malformed input', async () => {
      const { service, attempts } = setup();
      await expect(codeOf(service.checkInviteCode('u1', null, '7KQ2M9XR'))).resolves.toBe(
        'CIRCLE_CODE_INVALID:404',
      );
      await expect(codeOf(service.checkInviteCode('u1', circle, '!!'))).resolves.toBe(
        'CIRCLE_CODE_INVALID:404',
      );
      expect(attempts.findOneAndUpdate).toHaveBeenCalledTimes(2);
      expect(attempts.updateOne).not.toHaveBeenCalled();
    });

    it('locks after 10 failures in the hour, even for the right code, without counting the lock', async () => {
      const { service, attempts } = setup(MAX_INVITE_FAILURES_PER_HOUR);
      await expect(codeOf(service.checkInviteCode('u1', circle, '7KQ2M9XR'))).resolves.toBe(
        'INVITE_ATTEMPTS_LOCKED:429',
      );
      expect(attempts.updateOne).toHaveBeenCalledWith(key(), refund);
    });

    it('still allows the 10th attempt', async () => {
      const { service } = setup(MAX_INVITE_FAILURES_PER_HOUR - 1);
      await expect(codeOf(service.checkInviteCode('u1', circle, '7KQ2M9XR'))).resolves.toBe('OK');
    });
  });

  describe('assertCanJoin', () => {
    const { service } = setup();
    it('lets anyone join an open circle', () => {
      expect(() => {
        service.assertCanJoin(null, { womenOnly: false });
      }).not.toThrow();
    });
    it('lets women join a women-only circle', () => {
      expect(() => {
        service.assertCanJoin('female', { womenOnly: true });
      }).not.toThrow();
    });
    it.each(['male', 'other', 'prefer_not', null, undefined])('blocks %p from women-only', (g) => {
      expect(() => {
        service.assertCanJoin(g, { womenOnly: true });
      }).toThrow(AppException);
      try {
        service.assertCanJoin(g, { womenOnly: true });
      } catch (e) {
        expect((e as AppException).code).toBe('WOMEN_ONLY_NOT_ALLOWED');
        expect((e as AppException).getStatus()).toBe(403);
      }
    });
  });

  describe('assertCanCreateCircle', () => {
    it('records the attempt first and keeps it while within the limit', async () => {
      const { service, creations } = setup(0, MAX_CIRCLES_PER_DAY - 1);
      await expect(codeOf(service.assertCanCreateCircle('u1'))).resolves.toBe('OK');
      expect(creations.create).toHaveBeenCalledWith({ userId: 'u1', createdAt: new Date() });
      expect(creations.countDocuments).toHaveBeenCalledWith({
        userId: 'u1',
        createdAt: { $gt: new Date(Date.now() - 24 * HOUR_MS) },
      });
      expect(creations.deleteOne).not.toHaveBeenCalled();
    });

    it('returns 429 THROTTLED past 3 in 24 h and removes its own attempt', async () => {
      const { service, creations } = setup(0, MAX_CIRCLES_PER_DAY);
      await expect(codeOf(service.assertCanCreateCircle('u1'))).resolves.toBe('THROTTLED:429');
      expect(creations.deleteOne).toHaveBeenCalledWith({ _id: 'attempt-1' });
    });
  });

  it('delegates code helpers and email domain', async () => {
    const { service } = setup();
    expect(service.generateInviteCode()).toHaveLength(8);
    expect(service.normalizeInviteCode('7kq2m9xr')).toBe('7KQ2M9XR');
    await expect(service.verifiedEmailDomain('a@abes.ac.in', true)).resolves.toBe('abes.ac.in');
    await expect(service.verifiedEmailDomain('a@gmail.com', true)).resolves.toBeNull();
  });
});

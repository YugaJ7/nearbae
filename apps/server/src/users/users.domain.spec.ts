import { Types } from 'mongoose';

import { NO_ME_CONTEXT, toMe } from './me.mapper';
import { onboardingFlags } from './onboarding';
import { storedUser } from './testing/user.fixtures';
import {
  AVATAR_COLOR_IDS,
  defaultAvatarColor,
  normalizeEmail,
  UPI_ID_PATTERN,
} from './user.constants';

const CURRENT = { termsVersion: '1.0', privacyVersion: '1.0' };
const ACCEPTED = {
  termsVersion: '1.0',
  privacyVersion: '1.0',
  acceptedAt: new Date('2026-12-10T10:00:00Z'),
  ageConfirmedAt: new Date('2026-12-10T10:00:00Z'),
};

describe('onboardingFlags', () => {
  it('asks a new user for everything', () => {
    expect(onboardingFlags(storedUser(), CURRENT, false)).toEqual({
      legal: true,
      profile: true,
      circle: true,
    });
  });

  it('is clear for an onboarded user with a verified circle', () => {
    const user = storedUser({ legal: ACCEPTED, name: 'Aditi', gender: 'female' });

    expect(onboardingFlags(user, CURRENT, true)).toEqual({
      legal: false,
      profile: false,
      circle: false,
    });
  });

  it.each([
    ['terms', { termsVersion: '1.1', privacyVersion: '1.0' }],
    ['privacy', { termsVersion: '1.0', privacyVersion: '2.0' }],
  ])('asks again when the %s version changes', (_label, current) => {
    const user = storedUser({ legal: ACCEPTED });

    expect(onboardingFlags(user, current, false).legal).toBe(true);
  });

  it('needs a profile until both name and gender are set', () => {
    expect(onboardingFlags(storedUser({ name: 'Aditi' }), CURRENT, false).profile).toBe(true);
    expect(onboardingFlags(storedUser({ gender: 'male' }), CURRENT, false).profile).toBe(true);
    expect(onboardingFlags(storedUser({ name: '', gender: 'male' }), CURRENT, false).profile).toBe(
      true,
    );
  });
});

describe('toMe', () => {
  it('maps a new user with nulls for missing optional fields', () => {
    const user = storedUser();

    const me = toMe(user, NO_ME_CONTEXT);

    expect(me).toEqual({
      id: user._id.toHexString(),
      email: 'aditi@abes.ac.in',
      emailDomain: 'abes.ac.in',
      name: null,
      gender: null,
      avatar: { type: 'initial', value: 'blue' },
      upiId: null,
      stats: { ratingUp: 0, ratingDown: 0, ordersPooled: 0, feesSavedInr: 0 },
      settings: user.settings,
      legal: null,
      status: 'active',
      verified: false,
      activeGroupId: null,
      activeIntentId: null,
      createdAt: '2026-12-10T00:00:00.000Z',
    });
  });

  it('maps an onboarded user and never leaks internal fields', () => {
    const groupId = new Types.ObjectId();
    const user = storedUser({
      name: 'Aditi',
      gender: 'female',
      upiId: 'aditi@okicici',
      legal: ACCEPTED,
      activeGroupId: groupId,
      moderation: { openReportCount: 2, hiddenFromNearby: false },
    });

    const me = toMe(user, { verified: true, activeIntentId: 'abc' });

    expect(me).toMatchObject({
      name: 'Aditi',
      gender: 'female',
      upiId: 'aditi@okicici',
      legal: {
        termsVersion: '1.0',
        privacyVersion: '1.0',
        acceptedAt: '2026-12-10T10:00:00.000Z',
        ageConfirmedAt: '2026-12-10T10:00:00.000Z',
      },
      verified: true,
      activeGroupId: groupId.toHexString(),
      activeIntentId: 'abc',
    });
    for (const internal of ['firebaseUid', 'moderation', '_id', 'updatedAt', 'emailVerified']) {
      expect(me).not.toHaveProperty(internal);
    }
  });

  it('refuses a soft-deleted user without an email', () => {
    expect(() => toMe(storedUser({ email: undefined }), NO_ME_CONTEXT)).toThrow();
  });

  it('ignores extra legacy settings keys on stored documents', () => {
    const base = storedUser();
    const user = storedUser({
      settings: {
        ...base.settings,
        legacyRemovedFlag: true,
      } as unknown as typeof base.settings,
    });

    const me = toMe(user, NO_ME_CONTEXT);

    expect(me.settings).toEqual(base.settings);
    expect(me.settings).not.toHaveProperty('legacyRemovedFlag');
  });
});

describe('user constants', () => {
  it('picks a stable palette colour per uid', () => {
    expect(defaultAvatarColor('uid-1')).toBe(defaultAvatarColor('uid-1'));
    const colours = new Set(['a', 'b', 'c', 'd', 'e', 'f', 'g', 'h'].map(defaultAvatarColor));
    expect([...colours].every((c) => (AVATAR_COLOR_IDS as readonly string[]).includes(c))).toBe(
      true,
    );
    expect(colours.size).toBeGreaterThan(1);
  });

  it.each([
    [' Aditi@ABES.ac.in ', { email: 'aditi@abes.ac.in', emailDomain: 'abes.ac.in' }],
    ['no-at', undefined],
    ['@domain.in', undefined],
    ['user@', undefined],
    [`${'a'.repeat(250)}@x.in`, undefined],
  ])('normalizes %j', (raw, expected) => {
    expect(normalizeEmail(raw)).toEqual(expected);
  });

  it.each([
    ['aditi@okicici', true],
    ['a.b-c_d@ybl', true],
    ['x@okicici', false],
    ['aditi@ok1', false],
    ['aditi okicici', false],
  ])('UPI pattern on %j is %s', (upiId, valid) => {
    expect(UPI_ID_PATTERN.test(upiId)).toBe(valid);
  });
});

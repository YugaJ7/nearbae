import { HttpStatus } from '@nestjs/common';

import type { AppConfigService } from '../app-config/app-config.service';
import { AppException } from '../common/errors/app-exception';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import { storedUser } from '../users/testing/user.fixtures';
import { UPI_ID_MAX_LENGTH } from '../users/user.constants';
import type { User } from '../users/user.schema';
import type { ProfileSet, ProfileUnsetKey, UsersRepository } from '../users/users.repository';
import type { UsersService } from '../users/users.service';
import type { CirclesService } from '../circles/circles.service';
import { MeService } from './me.service';

const IDENTITY: VerifiedIdentity = {
  uid: 'uid-1',
  email: 'aditi@abes.ac.in',
  emailVerified: true,
  signInProvider: 'google.com',
  adminClaim: false,
};

const CURRENT_LEGAL = { termsVersion: '1.0', privacyVersion: '1.0' };

/** An active user who accepted the current terms, so profile updates are allowed. */
function acceptedUser(overrides: Partial<User> = {}): User {
  const at = new Date('2026-12-01T00:00:00Z');
  return storedUser({
    legal: { ...CURRENT_LEGAL, acceptedAt: at, ageConfirmedAt: at },
    ...overrides,
  });
}

function makeService(overrides: {
  requireActiveUser?: jest.Mock;
  updateProfile?: jest.Mock;
  replaceSettings?: jest.Mock;
  countMemberships?: jest.Mock;
}) {
  const users = {
    requireActiveUser: overrides.requireActiveUser ?? jest.fn(),
  } as unknown as UsersService;
  const repository = {
    updateProfile: overrides.updateProfile ?? jest.fn(),
    replaceSettings: overrides.replaceSettings ?? jest.fn(),
  } as unknown as UsersRepository;

  const circles = {
    countMemberships: overrides.countMemberships ?? jest.fn().mockResolvedValue(0),
  } as unknown as CirclesService;

  return {
    service: new MeService(
      users,
      repository,
      {
        getConfig: () => ({ legal: CURRENT_LEGAL }),
      } as unknown as AppConfigService,
      circles,
    ),
    users: users as unknown as { requireActiveUser: jest.Mock },
    repository: repository as unknown as { updateProfile: jest.Mock; replaceSettings: jest.Mock },
  };
}

describe('MeService', () => {
  it('get() maps the active user to Me', async () => {
    const user = acceptedUser({ name: 'Aditi', gender: 'female', upiId: 'aditi@okicici' });
    const { service } = makeService({
      requireActiveUser: jest.fn().mockResolvedValue(user),
    });

    const me = await service.get(IDENTITY);

    expect(me.id).toBe(user._id.toHexString());
    expect(me.email).toBe('aditi@abes.ac.in');
    expect(me.name).toBe('Aditi');
    expect(me.gender).toBe('female');
    expect(me.upiId).toBe('aditi@okicici');
  });

  it('rejects an empty update with 400 VALIDATION_FAILED and does not write', async () => {
    const user = acceptedUser();
    const updateProfile = jest.fn();
    const { service } = makeService({
      requireActiveUser: jest.fn().mockResolvedValue(user),
      updateProfile,
    });

    await expect(service.update(IDENTITY, {})).rejects.toMatchObject({
      code: 'VALIDATION_FAILED',
      status: HttpStatus.BAD_REQUEST,
      details: { fields: {} },
    });
    expect(updateProfile).not.toHaveBeenCalled();
  });

  it.each(['aditi', 'a@1', `${'a'.repeat(UPI_ID_MAX_LENGTH - 7)}@okicici`])(
    'rejects invalid UPI ID %p with 400 INVALID_UPI_ID and does not write',
    async (badUpi) => {
      const user = acceptedUser();
      const updateProfile = jest.fn();
      const { service } = makeService({
        requireActiveUser: jest.fn().mockResolvedValue(user),
        updateProfile,
      });

      await expect(service.update(IDENTITY, { upiId: badUpi })).rejects.toMatchObject({
        code: 'INVALID_UPI_ID',
        status: HttpStatus.BAD_REQUEST,
      });
      expect(updateProfile).not.toHaveBeenCalled();
    },
  );

  it('valid update writes expected set/unset and returns Me', async () => {
    const user = acceptedUser();
    const updateProfile = jest
      .fn()
      .mockImplementation((_id: unknown, set: ProfileSet) => Promise.resolve({ ...user, ...set }));
    const { service } = makeService({
      requireActiveUser: jest.fn().mockResolvedValue(user),
      updateProfile,
    });

    const me = await service.update(IDENTITY, {
      name: 'Aditi',
      avatar: { type: 'initial', value: 'teal' },
      gender: 'female',
      upiId: 'aditi@okicici',
    });

    expect(updateProfile).toHaveBeenCalledTimes(1);
    const [calledId, set, unset] = updateProfile.mock.calls[0] as [
      unknown,
      ProfileSet,
      ProfileUnsetKey[],
    ];
    expect(calledId).toEqual(user._id);
    expect(set).toEqual({
      name: 'Aditi',
      avatar: { type: 'initial', value: 'teal' },
      gender: 'female',
      upiId: 'aditi@okicici',
    });
    expect(unset).toEqual([]);
    expect(me.name).toBe('Aditi');
    expect(me.avatar).toEqual({ type: 'initial', value: 'teal' });
    expect(me.gender).toBe('female');
    expect(me.upiId).toBe('aditi@okicici');
  });

  it('upiId: null passes unset [upiId] and clears upiId in response', async () => {
    const user = acceptedUser({ upiId: 'aditi@okicici' });
    const updateProfile = jest.fn().mockResolvedValue(acceptedUser({ _id: user._id }));
    const { service } = makeService({
      requireActiveUser: jest.fn().mockResolvedValue(user),
      updateProfile,
    });

    const me = await service.update(IDENTITY, { upiId: null });

    expect(updateProfile).toHaveBeenCalledWith(user._id, {}, ['upiId']);
    expect(me.upiId).toBeNull();
  });

  it('sets settings.womenOnlyRadar: false when gender is non-female, but not when female', async () => {
    const user = acceptedUser({
      settings: { ...acceptedUser().settings, womenOnlyRadar: true },
    });
    const updateProfile = jest.fn().mockResolvedValue({
      ...user,
      gender: 'male',
      settings: { ...user.settings, womenOnlyRadar: false },
    });
    const { service } = makeService({
      requireActiveUser: jest.fn().mockResolvedValue(user),
      updateProfile,
    });

    await service.update(IDENTITY, { gender: 'male' });
    expect(updateProfile).toHaveBeenCalledWith(
      user._id,
      { gender: 'male', 'settings.womenOnlyRadar': false },
      [],
    );

    updateProfile.mockClear();
    await service.update(IDENTITY, { gender: 'female' });
    expect(updateProfile).toHaveBeenCalledWith(user._id, { gender: 'female' }, []);
  });

  it('propagates the error from requireActiveUser when repository returns null', async () => {
    const user = acceptedUser();
    const suspended = new AppException(
      'ACCOUNT_SUSPENDED',
      'Account is suspended',
      HttpStatus.FORBIDDEN,
    );
    const requireActiveUser = jest
      .fn()
      .mockResolvedValueOnce(user)
      .mockRejectedValueOnce(suspended);
    const updateProfile = jest.fn().mockResolvedValue(null);
    const { service } = makeService({ requireActiveUser, updateProfile });

    await expect(service.update(IDENTITY, { name: 'Aditi' })).rejects.toBe(suspended);
    expect(requireActiveUser).toHaveBeenCalledTimes(2);
  });
  it.each([
    ['never accepted', storedUser()],
    [
      'accepted an older version',
      acceptedUser({
        legal: {
          termsVersion: '0.9',
          privacyVersion: '1.0',
          acceptedAt: new Date('2026-01-01T00:00:00Z'),
          ageConfirmedAt: new Date('2026-01-01T00:00:00Z'),
        },
      }),
    ],
  ])(
    '403 LEGAL_ACCEPTANCE_REQUIRED when the user %s, before any validation or write',
    async (_label, user) => {
      const updateProfile = jest.fn();
      const { service } = makeService({
        requireActiveUser: jest.fn().mockResolvedValue(user),
        updateProfile,
      });

      await expect(service.update(IDENTITY, { gender: 'female' })).rejects.toMatchObject({
        code: 'LEGAL_ACCEPTANCE_REQUIRED',
        status: HttpStatus.FORBIDDEN,
      });
      await expect(service.update(IDENTITY, {})).rejects.toMatchObject({
        code: 'LEGAL_ACCEPTANCE_REQUIRED',
      });
      expect(updateProfile).not.toHaveBeenCalled();
    },
  );

  it('get() is not gated by legal acceptance', async () => {
    const { service } = makeService({
      requireActiveUser: jest.fn().mockResolvedValue(storedUser()),
    });

    await expect(service.get(IDENTITY)).resolves.toMatchObject({ legal: null });
  });

  describe('replaceSettings', () => {
    const validSettings = {
      notifications: {
        nearby_orders: false,
        requests: true,
        order_updates: false,
        order_runs: true,
        messages: false,
      },
      womenOnlyRadar: true,
      verifiedOnly: true,
      theme: 'dark' as const,
    };

    it('replaces and returns settings for an active female user', async () => {
      const user = storedUser({ gender: 'female' });
      const replaceSettings = jest.fn().mockResolvedValue({ ...user, settings: validSettings });
      const { service } = makeService({
        requireActiveUser: jest.fn().mockResolvedValue(user),
        replaceSettings,
      });

      const result = await service.replaceSettings(IDENTITY, validSettings);

      expect(replaceSettings).toHaveBeenCalledWith(user._id, validSettings);
      expect(result).toEqual(validSettings);
    });

    it('rejects womenOnlyRadar: true for non-female user with 403 WOMEN_ONLY_NOT_ALLOWED', async () => {
      const user = storedUser({ gender: 'male' });
      const replaceSettings = jest.fn();
      const { service } = makeService({
        requireActiveUser: jest.fn().mockResolvedValue(user),
        replaceSettings,
      });

      await expect(service.replaceSettings(IDENTITY, validSettings)).rejects.toMatchObject({
        code: 'WOMEN_ONLY_NOT_ALLOWED',
        status: HttpStatus.FORBIDDEN,
      });
      expect(replaceSettings).not.toHaveBeenCalled();
    });

    it('propagates error from requireActiveUser when repository returns null', async () => {
      const user = storedUser({ gender: 'female' });
      const suspended = new AppException(
        'ACCOUNT_SUSPENDED',
        'Account is suspended',
        HttpStatus.FORBIDDEN,
      );
      const requireActiveUser = jest
        .fn()
        .mockResolvedValueOnce(user)
        .mockRejectedValueOnce(suspended);
      const replaceSettings = jest.fn().mockResolvedValue(null);
      const { service } = makeService({ requireActiveUser, replaceSettings });

      await expect(service.replaceSettings(IDENTITY, validSettings)).rejects.toBe(suspended);
      expect(requireActiveUser).toHaveBeenCalledTimes(2);
    });

    it('rejects WOMEN_ONLY_NOT_ALLOWED when gender changed before the write', async () => {
      const requireActiveUser = jest
        .fn()
        .mockResolvedValueOnce(storedUser({ gender: 'female' }))
        .mockResolvedValueOnce(storedUser({ gender: 'male' }));
      const replaceSettings = jest.fn().mockResolvedValue(null);
      const { service } = makeService({ requireActiveUser, replaceSettings });

      await expect(service.replaceSettings(IDENTITY, validSettings)).rejects.toMatchObject({
        code: 'WOMEN_ONLY_NOT_ALLOWED',
      });
    });
  });

  it('get reports verified when the user belongs to a circle', async () => {
    const { service } = makeService({
      requireActiveUser: jest.fn().mockResolvedValue(storedUser()),
      countMemberships: jest.fn().mockResolvedValue(2),
    });
    await expect(service.get(IDENTITY)).resolves.toMatchObject({ verified: true });
  });
});

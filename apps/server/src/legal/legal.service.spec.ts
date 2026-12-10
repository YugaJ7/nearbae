import { HttpStatus } from '@nestjs/common';

import type { AppConfigDto, LegalCurrentDto } from '../app-config/app-config.dto';
import type { AppConfigService } from '../app-config/app-config.service';
import { AppException } from '../common/errors/app-exception';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import { storedUser } from '../users/testing/user.fixtures';
import type { User } from '../users/user.schema';
import type { UsersRepository } from '../users/users.repository';
import type { UsersService } from '../users/users.service';
import { LegalService } from './legal.service';

const IDENTITY: VerifiedIdentity = {
  uid: 'uid-1',
  email: 'aditi@abes.ac.in',
  emailVerified: true,
  signInProvider: 'google.com',
  adminClaim: false,
};

const CURRENT_LEGAL: LegalCurrentDto = {
  termsVersion: '1.0',
  privacyVersion: '1.0',
  termsUrl: 'https://nearbae-in.web.app/terms',
  privacyUrl: 'https://nearbae-in.web.app/privacy',
  deleteAccountUrl: 'https://nearbae-in.web.app/delete-account',
};

function makeService(overrides: {
  requireActiveUser?: jest.Mock;
  recordLegalAcceptance?: jest.Mock;
}) {
  const users = {
    requireActiveUser: overrides.requireActiveUser ?? jest.fn(),
  } as unknown as UsersService;
  const repository = {
    recordLegalAcceptance: overrides.recordLegalAcceptance ?? jest.fn(),
  } as unknown as UsersRepository;
  const appConfig = {
    getConfig: () => ({ legal: CURRENT_LEGAL }) as AppConfigDto,
  } as unknown as AppConfigService;

  return {
    service: new LegalService(users, repository, appConfig),
    users: users as unknown as { requireActiveUser: jest.Mock },
    repository: repository as unknown as { recordLegalAcceptance: jest.Mock },
  };
}

function legalState(termsVersion: string, privacyVersion: string): NonNullable<User['legal']> {
  const at = new Date('2026-12-01T00:00:00.000Z');
  return { termsVersion, privacyVersion, acceptedAt: at, ageConfirmedAt: at };
}

describe('LegalService', () => {
  it('getCurrent() returns the configured legal block', () => {
    const { service } = makeService({});
    expect(service.getCurrent()).toEqual(CURRENT_LEGAL);
  });

  it('rejects ageConfirmed=false with 400 AGE_CONFIRMATION_REQUIRED and does not write', async () => {
    const user = storedUser();
    const recordLegalAcceptance = jest.fn();
    const { service } = makeService({
      requireActiveUser: jest.fn().mockResolvedValue(user),
      recordLegalAcceptance,
    });

    await expect(
      service.accept(IDENTITY, { termsVersion: '1.0', privacyVersion: '1.0', ageConfirmed: false }),
    ).rejects.toMatchObject({
      code: 'AGE_CONFIRMATION_REQUIRED',
      status: HttpStatus.BAD_REQUEST,
    });
    expect(recordLegalAcceptance).not.toHaveBeenCalled();
  });

  it('rejects outdated versions with 409 LEGAL_VERSION_OUTDATED and current versions in details', async () => {
    const user = storedUser();
    const recordLegalAcceptance = jest.fn();
    const { service } = makeService({
      requireActiveUser: jest.fn().mockResolvedValue(user),
      recordLegalAcceptance,
    });

    await expect(
      service.accept(IDENTITY, { termsVersion: '0.9', privacyVersion: '1.0', ageConfirmed: true }),
    ).rejects.toMatchObject({
      code: 'LEGAL_VERSION_OUTDATED',
      status: HttpStatus.CONFLICT,
      details: { termsVersion: '1.0', privacyVersion: '1.0' },
    });
    expect(recordLegalAcceptance).not.toHaveBeenCalled();
  });

  it('first acceptance writes legal with equal timestamps and returns Me with legal set', async () => {
    const user = storedUser();
    const recordLegalAcceptance = jest
      .fn()
      .mockImplementation((_id: unknown, legal: NonNullable<User['legal']>) =>
        Promise.resolve({ ...user, legal }),
      );
    const { service } = makeService({
      requireActiveUser: jest.fn().mockResolvedValue(user),
      recordLegalAcceptance,
    });

    const before = Date.now();
    const me = await service.accept(IDENTITY, {
      termsVersion: '1.0',
      privacyVersion: '1.0',
      ageConfirmed: true,
    });
    const after = Date.now();

    expect(recordLegalAcceptance).toHaveBeenCalledTimes(1);
    const [calledUserId, writtenLegal] = recordLegalAcceptance.mock.calls[0] as [
      unknown,
      NonNullable<User['legal']>,
    ];
    expect(calledUserId).toEqual(user._id);
    expect(writtenLegal.termsVersion).toBe('1.0');
    expect(writtenLegal.privacyVersion).toBe('1.0');
    expect(writtenLegal.acceptedAt).toEqual(writtenLegal.ageConfirmedAt);
    expect(writtenLegal.acceptedAt.getTime()).toBeGreaterThanOrEqual(before);
    expect(writtenLegal.acceptedAt.getTime()).toBeLessThanOrEqual(after);

    expect(me.legal).toEqual({
      termsVersion: '1.0',
      privacyVersion: '1.0',
      acceptedAt: writtenLegal.acceptedAt.toISOString(),
      ageConfirmedAt: writtenLegal.ageConfirmedAt.toISOString(),
    });
  });

  it('is idempotent when user already accepted the current versions', async () => {
    const existingLegal = legalState('1.0', '1.0');
    const user = storedUser({ legal: existingLegal });
    const recordLegalAcceptance = jest.fn();
    const { service } = makeService({
      requireActiveUser: jest.fn().mockResolvedValue(user),
      recordLegalAcceptance,
    });

    const me = await service.accept(IDENTITY, {
      termsVersion: '1.0',
      privacyVersion: '1.0',
      ageConfirmed: true,
    });

    expect(recordLegalAcceptance).not.toHaveBeenCalled();
    expect(me.legal).toEqual({
      termsVersion: '1.0',
      privacyVersion: '1.0',
      acceptedAt: existingLegal.acceptedAt.toISOString(),
      ageConfirmedAt: existingLegal.ageConfirmedAt.toISOString(),
    });
  });

  it('writes new versions when user previously accepted an older version', async () => {
    const user = storedUser({ legal: legalState('0.9', '0.9') });
    const recordLegalAcceptance = jest
      .fn()
      .mockImplementation((_id: unknown, legal: NonNullable<User['legal']>) =>
        Promise.resolve({ ...user, legal }),
      );
    const { service } = makeService({
      requireActiveUser: jest.fn().mockResolvedValue(user),
      recordLegalAcceptance,
    });

    const me = await service.accept(IDENTITY, {
      termsVersion: '1.0',
      privacyVersion: '1.0',
      ageConfirmed: true,
    });

    expect(recordLegalAcceptance).toHaveBeenCalledTimes(1);
    expect(me.legal?.termsVersion).toBe('1.0');
    expect(me.legal?.privacyVersion).toBe('1.0');
  });

  it('propagates the error from requireActiveUser when repository returns null', async () => {
    const user = storedUser();
    const suspended = new AppException(
      'ACCOUNT_SUSPENDED',
      'Account is suspended',
      HttpStatus.FORBIDDEN,
    );
    const requireActiveUser = jest
      .fn()
      .mockResolvedValueOnce(user)
      .mockRejectedValueOnce(suspended);
    const recordLegalAcceptance = jest.fn().mockResolvedValue(null);
    const { service } = makeService({ requireActiveUser, recordLegalAcceptance });

    await expect(
      service.accept(IDENTITY, { termsVersion: '1.0', privacyVersion: '1.0', ageConfirmed: true }),
    ).rejects.toBe(suspended);
    expect(requireActiveUser).toHaveBeenCalledTimes(2);
  });
});

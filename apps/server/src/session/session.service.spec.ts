import type { ConfigService } from '@nestjs/config';

import type { CirclesService } from '../circles/circles.service';
import type { Env } from '../config/env.validation';
import type { AppConfigService } from '../app-config/app-config.service';
import type { AppConfigDto } from '../app-config/app-config.dto';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import { storedUser } from '../users/testing/user.fixtures';
import type { User } from '../users/user.schema';
import type { SessionUser, UsersService } from '../users/users.service';
import { SessionService } from './session.service';

const IDENTITY: VerifiedIdentity = {
  uid: 'uid-1',
  email: 'aditi@abes.ac.in',
  emailVerified: true,
  signInProvider: 'google.com',
  adminClaim: false,
};

const LEGAL_V1 = { legal: { termsVersion: '1.0', privacyVersion: '1.0' } } as AppConfigDto;

function circlesStub(joined: string[] = [], memberships = 0): CirclesService {
  return {
    autoJoinByEmail: jest.fn().mockResolvedValue(joined),
    countMemberships: jest.fn().mockResolvedValue(memberships),
  } as unknown as CirclesService;
}

function configReturning(circlesEnabled: boolean): ConfigService<Env, true> {
  return {
    get: jest.fn((key: string) => (key === 'CIRCLES_ENABLED' ? circlesEnabled : undefined)),
  } as unknown as ConfigService<Env, true>;
}

function serviceReturning(result: SessionUser, circlesEnabled = true): SessionService {
  const users = { startSession: jest.fn().mockResolvedValue(result) };
  const appConfig = { getConfig: () => LEGAL_V1 };
  return new SessionService(
    users as unknown as UsersService,
    appConfig as unknown as AppConfigService,
    circlesStub(),
    configReturning(circlesEnabled),
  );
}

function accepted(version: string): Pick<User, 'legal'> {
  const at = new Date('2026-12-01T00:00:00Z');
  return {
    legal: {
      termsVersion: version,
      privacyVersion: version,
      acceptedAt: at,
      ageConfirmedAt: at,
    },
  };
}

describe('SessionService', () => {
  it('a new user needs every onboarding step', async () => {
    const user = storedUser();
    const session = await serviceReturning({ user, isNewUser: true }).start(IDENTITY);

    expect(session.isNewUser).toBe(true);
    expect(session.needsOnboarding).toEqual({ legal: true, profile: true, circle: true });
    expect(session.autoJoinedCircleIds).toEqual([]);
    expect(session.user).toMatchObject({
      id: user._id.toHexString(),
      email: 'aditi@abes.ac.in',
      verified: false,
      activeIntentId: null,
      legal: null,
    });
  });

  it('a returning user with current legal and a profile only needs a circle', async () => {
    const user = storedUser({ ...accepted('1.0'), name: 'Aditi', gender: 'female' });
    const session = await serviceReturning({ user, isNewUser: false }).start(IDENTITY);

    expect(session.isNewUser).toBe(false);
    expect(session.needsOnboarding).toEqual({ legal: false, profile: false, circle: true });
    expect(session.user.legal?.termsVersion).toBe('1.0');
  });

  it('asks again for legal acceptance after a version bump', async () => {
    const user = storedUser({ ...accepted('0.9'), name: 'Aditi', gender: 'female' });
    const session = await serviceReturning({ user, isNewUser: false }).start(IDENTITY);

    expect(session.needsOnboarding.legal).toBe(true);
  });

  it('propagates account errors from UsersService', async () => {
    const users = { startSession: jest.fn().mockRejectedValue(new Error('suspended')) };
    const service = new SessionService(
      users as unknown as UsersService,
      { getConfig: () => LEGAL_V1 } as unknown as AppConfigService,
      circlesStub(),
      configReturning(true),
    );

    await expect(service.start(IDENTITY)).rejects.toThrow('suspended');
  });

  it('auto-joins by email domain and reports verified + circle flag', async () => {
    const users = {
      startSession: jest.fn().mockResolvedValue({ user: storedUser(), isNewUser: false }),
    };
    const circles = circlesStub(['c1'], 1);
    const service = new SessionService(
      users as unknown as UsersService,
      { getConfig: () => LEGAL_V1 } as unknown as AppConfigService,
      circles,
      configReturning(true),
    );
    const session = await service.start(IDENTITY);
    expect(session.autoJoinedCircleIds).toEqual(['c1']);
    expect(session.user.verified).toBe(true);
    expect(session.needsOnboarding.circle).toBe(false);
  });

  it('with CIRCLES_ENABLED=true a user with zero memberships needs circle onboarding', async () => {
    const user = storedUser({ ...accepted('1.0'), name: 'Aditi', gender: 'female' });
    const session = await serviceReturning({ user, isNewUser: false }, true).start(IDENTITY);

    expect(session.needsOnboarding.circle).toBe(true);
    expect(session.user.verified).toBe(false);
  });

  it('with CIRCLES_ENABLED=false a new user gets no circle onboarding step and no auto-join', async () => {
    const user = storedUser();
    const users = { startSession: jest.fn().mockResolvedValue({ user, isNewUser: true }) };
    const autoJoinByEmail = jest.fn().mockResolvedValue([]);
    const circles = {
      autoJoinByEmail,
      countMemberships: jest.fn().mockResolvedValue(0),
    } as unknown as CirclesService;
    const service = new SessionService(
      users as unknown as UsersService,
      { getConfig: () => LEGAL_V1 } as unknown as AppConfigService,
      circles,
      configReturning(false),
    );

    const session = await service.start(IDENTITY);

    expect(autoJoinByEmail).not.toHaveBeenCalled();
    expect(session.autoJoinedCircleIds).toEqual([]);
    expect(session.needsOnboarding).toEqual({ legal: true, profile: true, circle: false });
    expect(session.user.verified).toBe(false);
  });

  it('with CIRCLES_ENABLED=false auto-join is skipped even when a circle lists the email domain', async () => {
    const user = storedUser({ ...accepted('1.0'), name: 'Aditi', gender: 'female' });
    const users = { startSession: jest.fn().mockResolvedValue({ user, isNewUser: false }) };
    const autoJoinByEmail = jest.fn().mockResolvedValue(['c1']);
    const circles = {
      autoJoinByEmail,
      countMemberships: jest.fn().mockResolvedValue(1),
    } as unknown as CirclesService;
    const service = new SessionService(
      users as unknown as UsersService,
      { getConfig: () => LEGAL_V1 } as unknown as AppConfigService,
      circles,
      configReturning(false),
    );

    const session = await service.start(IDENTITY);

    expect(autoJoinByEmail).not.toHaveBeenCalled();
    expect(session.autoJoinedCircleIds).toEqual([]);
    expect(session.needsOnboarding.circle).toBe(false);
  });
});

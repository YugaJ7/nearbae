import type { AppConfigService } from '../app-config/app-config.service';
import { AppException } from '../common/errors/app-exception';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import { OnboardingGate } from './onboarding-gate';
import type { User } from './user.schema';
import type { UsersService } from './users.service';

const CURRENT = { termsVersion: '2026-12-01', privacyVersion: '2026-12-01' };
const identity = { uid: 'firebase-uid' } as VerifiedIdentity;

function makeGate(user: Partial<User>) {
  const requireActiveUser = jest.fn().mockResolvedValue(user);
  const users = { requireActiveUser } as unknown as UsersService;
  const appConfig = {
    getConfig: () => ({ legal: CURRENT }),
  } as unknown as AppConfigService;
  return { gate: new OnboardingGate(users, appConfig), requireActiveUser };
}

const onboarded: Partial<User> = {
  name: 'Neha',
  gender: 'prefer_not',
  legal: { ...CURRENT, acceptedAt: new Date(), ageConfirmedAt: new Date() },
};

async function codeOf(promise: Promise<unknown>): Promise<string> {
  try {
    await promise;
  } catch (error: unknown) {
    expect(error).toBeInstanceOf(AppException);
    expect((error as AppException).getStatus()).toBe(403);
    return (error as AppException).code;
  }
  throw new Error('expected a 403');
}

describe('OnboardingGate', () => {
  it('returns an onboarded user', async () => {
    const { gate } = makeGate(onboarded);
    await expect(gate.requireOnboardedUser(identity)).resolves.toEqual(onboarded);
  });

  it('requires the current legal versions first', async () => {
    const { gate } = makeGate({
      ...onboarded,
      legal: { ...CURRENT, termsVersion: 'old' },
    } as Partial<User>);
    expect(await codeOf(gate.requireOnboardedUser(identity))).toBe('LEGAL_ACCEPTANCE_REQUIRED');
  });

  it('requires a legal record at all', async () => {
    const { gate } = makeGate({ name: 'Neha', gender: 'female' });
    expect(await codeOf(gate.requireOnboardedUser(identity))).toBe('LEGAL_ACCEPTANCE_REQUIRED');
  });

  it('requires a complete profile', async () => {
    const { gate } = makeGate({ ...onboarded, name: '' });
    expect(await codeOf(gate.requireOnboardedUser(identity))).toBe('ONBOARDING_INCOMPLETE');
  });

  it('passes requireActiveUser through without onboarding checks', async () => {
    const { gate, requireActiveUser } = makeGate({ name: '' });
    await expect(gate.requireActiveUser(identity)).resolves.toEqual({ name: '' });
    expect(requireActiveUser).toHaveBeenCalledWith(identity);
  });
});

import { AppException } from '../common/errors/app-exception';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import type { AccountTombstones } from './account-tombstones';
import { storedUser } from './testing/user.fixtures';
import type { User } from './user.schema';
import type { NewUser, ProvisionResult, UsersRepository } from './users.repository';
import { UsersService } from './users.service';

function identity(overrides: Partial<VerifiedIdentity> = {}): VerifiedIdentity {
  return {
    uid: 'uid-1',
    email: 'Aditi@ABES.ac.in',
    emailVerified: true,
    signInProvider: 'google.com',
    adminClaim: false,
    ...overrides,
  };
}

class FakeTombstones {
  barred = false;

  isBarred(): Promise<boolean> {
    return Promise.resolve(this.barred);
  }
}

class FakeRepository {
  found: User | null = null;
  provisionResult: ProvisionResult = { kind: 'created', user: storedUser() };
  readonly provisioned: NewUser[] = [];

  findByFirebaseUid(): Promise<User | null> {
    return Promise.resolve(this.found);
  }

  provision(newUser: NewUser): Promise<ProvisionResult> {
    this.provisioned.push(newUser);
    return Promise.resolve(this.provisionResult);
  }
}

async function codeOf(promise: Promise<unknown>): Promise<string> {
  try {
    await promise;
  } catch (error: unknown) {
    if (error instanceof AppException) {
      return `${error.getStatus()} ${error.code} ${JSON.stringify(error.details)}`;
    }
    throw error;
  }
  throw new Error('expected an AppException');
}

describe('UsersService', () => {
  let repository: FakeRepository;
  let tombstones: FakeTombstones;
  let service: UsersService;

  beforeEach(() => {
    repository = new FakeRepository();
    tombstones = new FakeTombstones();
    service = new UsersService(
      repository as unknown as UsersRepository,
      tombstones as unknown as AccountTombstones,
    );
  });

  describe('startSession', () => {
    it('refuses someone who deleted a suspended account, and creates nothing', async () => {
      tombstones.barred = true;

      expect(await codeOf(service.startSession(identity()))).toBe('403 ACCOUNT_SUSPENDED {}');
      expect(repository.provisioned).toHaveLength(0);
    });

    it('creates a new user with a lowercased email, its domain and an initial avatar', async () => {
      const result = await service.startSession(identity());

      expect(result.isNewUser).toBe(true);
      expect(repository.provisioned).toHaveLength(1);
      const created = repository.provisioned[0];
      expect(created).toMatchObject({
        firebaseUid: 'uid-1',
        email: 'aditi@abes.ac.in',
        emailDomain: 'abes.ac.in',
        emailVerified: true,
        avatar: { type: 'initial' },
      });
    });

    it('returns an existing active user without provisioning', async () => {
      repository.found = storedUser();

      const result = await service.startSession(identity());

      expect(result.isNewUser).toBe(false);
      expect(repository.provisioned).toHaveLength(0);
    });

    it('reports an upsert that lost a race as an existing user', async () => {
      repository.provisionResult = { kind: 'existing', user: storedUser() };

      await expect(service.startSession(identity())).resolves.toMatchObject({ isNewUser: false });
    });

    it.each([
      ['unverified', { emailVerified: false }],
      ['missing', { email: undefined }],
      ['malformed', { email: 'no-at-sign' }],
    ])('rejects a %s email with 401 EMAIL_NOT_VERIFIED', async (_label, overrides) => {
      await expect(codeOf(service.startSession(identity(overrides)))).resolves.toBe(
        '401 EMAIL_NOT_VERIFIED {}',
      );
      expect(repository.provisioned).toHaveLength(0);
    });

    it('never reactivates a suspended user', async () => {
      repository.found = storedUser({ status: 'suspended' });

      await expect(codeOf(service.startSession(identity()))).resolves.toBe(
        '403 ACCOUNT_SUSPENDED {}',
      );
      expect(repository.provisioned).toHaveLength(0);
    });

    it('never reactivates a deleted user', async () => {
      repository.found = storedUser({ status: 'deleted' });

      await expect(codeOf(service.startSession(identity()))).resolves.toBe(
        '403 ACCOUNT_DELETED {}',
      );
    });

    it('rejects an email held by another account', async () => {
      repository.provisionResult = { kind: 'email_taken' };

      await expect(codeOf(service.startSession(identity()))).resolves.toBe(
        '403 FORBIDDEN {"reason":"email_in_use"}',
      );
    });
  });

  describe('requireActiveUser', () => {
    it('returns the active user', async () => {
      const user = storedUser();
      repository.found = user;

      await expect(service.requireActiveUser(identity())).resolves.toBe(user);
    });

    it('asks for a session when the user does not exist yet', async () => {
      await expect(codeOf(service.requireActiveUser(identity()))).resolves.toBe(
        '401 UNAUTHENTICATED {"reason":"session_required"}',
      );
    });

    it('rejects a suspended user', async () => {
      repository.found = storedUser({ status: 'suspended' });

      await expect(codeOf(service.requireActiveUser(identity()))).resolves.toBe(
        '403 ACCOUNT_SUSPENDED {}',
      );
    });
  });
});

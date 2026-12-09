import { HttpStatus, Injectable } from '@nestjs/common';

import { AppException } from '../common/errors/app-exception';
import type { VerifiedIdentity } from '../firebase/identity-verifier';
import { defaultAvatarColor, normalizeEmail } from './user.constants';
import type { User } from './user.schema';
import { UsersRepository } from './users.repository';

export interface SessionUser {
  readonly user: User;
  readonly isNewUser: boolean;
}

/** Account rules shared by every authenticated route (SPEC §13, ADR 0025, ADR 0028 item 12). */
@Injectable()
export class UsersService {
  constructor(private readonly repository: UsersRepository) {}

  /**
   * `POST /v1/auth/session`: returns the caller's user, creating it on first sign-in. Requires a
   * verified email. A `suspended` or `deleted` user is never re-created or reactivated.
   */
  async startSession(identity: VerifiedIdentity): Promise<SessionUser> {
    const normalized =
      identity.email === undefined || !identity.emailVerified
        ? undefined
        : normalizeEmail(identity.email);
    if (normalized === undefined) {
      throw new AppException(
        'EMAIL_NOT_VERIFIED',
        'A verified email is required to sign in',
        HttpStatus.UNAUTHORIZED,
      );
    }

    const existing = await this.repository.findByFirebaseUid(identity.uid);
    if (existing !== null) {
      return { user: assertActive(existing), isNewUser: false };
    }

    const result = await this.repository.provision({
      firebaseUid: identity.uid,
      email: normalized.email,
      emailDomain: normalized.emailDomain,
      emailVerified: true,
      avatar: { type: 'initial', value: defaultAvatarColor(identity.uid) },
    });
    if (result.kind === 'email_taken') {
      throw new AppException(
        'FORBIDDEN',
        'This email belongs to another account',
        HttpStatus.FORBIDDEN,
        { reason: 'email_in_use' },
      );
    }
    return { user: assertActive(result.user), isNewUser: result.kind === 'created' };
  }

  /**
   * The active user behind a verified token, for every route except the session start. A token
   * with no user yet returns 401 `session_required` so the app calls `POST /v1/auth/session`.
   */
  async requireActiveUser(identity: VerifiedIdentity): Promise<User> {
    const user = await this.repository.findByFirebaseUid(identity.uid);
    if (user === null) {
      throw new AppException('UNAUTHENTICATED', 'Start a session first', HttpStatus.UNAUTHORIZED, {
        reason: 'session_required',
      });
    }
    return assertActive(user);
  }
}

function assertActive(user: User): User {
  switch (user.status) {
    case 'active':
      return user;
    case 'suspended':
      throw new AppException('ACCOUNT_SUSPENDED', 'Account is suspended', HttpStatus.FORBIDDEN);
    case 'deleted':
      throw new AppException('ACCOUNT_DELETED', 'Account was deleted', HttpStatus.FORBIDDEN);
  }
}

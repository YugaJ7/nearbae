import { HttpStatus } from '@nestjs/common';

import { AppException } from '../../src/common/errors/app-exception';
import type {
  IdentityVerifier,
  VerifiedIdentity,
  VerifyIdTokenOptions,
} from '../../src/firebase/identity-verifier';

/** App Check token the fake accepts; anything else is rejected with APP_CHECK_FAILED. */
export const FAKE_APP_CHECK_TOKEN = 'fake-app-check-ok';

export interface FakeIdTokenClaims {
  readonly email?: string;
  readonly emailVerified?: boolean;
  readonly signInProvider?: string;
  readonly admin?: boolean;
}

/**
 * In-memory stand-in for firebase-admin in e2e tests. Tests mint tokens with {@link idToken};
 * unknown tokens are rejected like an invalid JWT, and revoked uids fail only with checkRevoked.
 */
export class FakeIdentityVerifier implements IdentityVerifier {
  readonly calls: { token: string; checkRevoked: boolean }[] = [];
  private readonly tokens = new Map<string, VerifiedIdentity>();
  private readonly revokedUids = new Set<string>();

  idToken(uid: string, claims: FakeIdTokenClaims = {}): string {
    const token = `fake-id-token:${uid}:${this.tokens.size}`;
    this.tokens.set(token, {
      uid,
      email: claims.email ?? `${uid}@example.com`,
      emailVerified: claims.emailVerified ?? true,
      signInProvider: claims.signInProvider ?? 'google.com',
      adminClaim: claims.admin ?? false,
    });
    return token;
  }

  revoke(uid: string): void {
    this.revokedUids.add(uid);
  }

  async verifyIdToken(token: string, options: VerifyIdTokenOptions): Promise<VerifiedIdentity> {
    this.calls.push({ token, checkRevoked: options.checkRevoked });
    const identity = this.tokens.get(token);
    if (identity === undefined) {
      throw new AppException('UNAUTHENTICATED', 'ID token rejected', HttpStatus.UNAUTHORIZED, {
        reason: 'token_invalid',
      });
    }
    if (options.checkRevoked && this.revokedUids.has(identity.uid)) {
      throw new AppException('UNAUTHENTICATED', 'ID token rejected', HttpStatus.UNAUTHORIZED, {
        reason: 'token_revoked',
      });
    }
    return Promise.resolve(identity);
  }

  async verifyAppCheckToken(token: string): Promise<void> {
    if (token !== FAKE_APP_CHECK_TOKEN) {
      throw new AppException(
        'APP_CHECK_FAILED',
        'App Check token rejected',
        HttpStatus.UNAUTHORIZED,
      );
    }
    return Promise.resolve();
  }
}

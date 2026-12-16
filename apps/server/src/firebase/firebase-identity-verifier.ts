import { HttpStatus, Logger } from '@nestjs/common';
import type { AppCheck } from 'firebase-admin/app-check';
import type { Auth, DecodedIdToken } from 'firebase-admin/auth';

import { AppException } from '../common/errors/app-exception';
import type { IdentityVerifier, VerifiedIdentity, VerifyIdTokenOptions } from './identity-verifier';

type IdTokenPort = Pick<Auth, 'verifyIdToken'>;
type AppCheckPort = Pick<AppCheck, 'verifyToken'>;

/** firebase-admin error codes that mean "this caller's token is not acceptable" → 401 + reason. */
const REJECTED_ID_TOKEN_REASONS: Readonly<Record<string, string>> = {
  'auth/id-token-expired': 'token_expired',
  'auth/id-token-revoked': 'token_revoked',
  'auth/argument-error': 'token_invalid',
  'auth/invalid-id-token': 'token_invalid',
  'auth/user-not-found': 'user_not_found',
};
const DISABLED_USER = 'auth/user-disabled';
const REJECTED_APP_CHECK_CODES: ReadonlySet<string> = new Set([
  'app-check/app-check-token-expired',
  'app-check/invalid-argument',
]);

function firebaseErrorCode(error: unknown): string | undefined {
  if (typeof error === 'object' && error !== null && 'code' in error) {
    return typeof error.code === 'string' ? error.code : undefined;
  }
  return undefined;
}

function toIdentity(decoded: DecodedIdToken): VerifiedIdentity {
  return {
    uid: decoded.uid,
    email: decoded.email,
    emailVerified: decoded.email_verified === true,
    signInProvider: decoded.firebase.sign_in_provider,
    adminClaim: decoded.admin === true,
    expiresAt: Number.isFinite(decoded.exp) ? new Date(decoded.exp * 1000) : undefined,
  };
}

/** `IdentityVerifier` backed by firebase-admin. Never logs tokens or error messages, only codes. */
export class FirebaseIdentityVerifier implements IdentityVerifier {
  private readonly logger = new Logger(FirebaseIdentityVerifier.name);

  constructor(
    private readonly auth: IdTokenPort,
    private readonly appCheck: AppCheckPort,
  ) {}

  async verifyIdToken(token: string, options: VerifyIdTokenOptions): Promise<VerifiedIdentity> {
    try {
      return toIdentity(await this.auth.verifyIdToken(token, options.checkRevoked));
    } catch (error) {
      throw this.idTokenFailure(firebaseErrorCode(error));
    }
  }

  async verifyAppCheckToken(token: string): Promise<void> {
    try {
      await this.appCheck.verifyToken(token);
    } catch (error) {
      const code = firebaseErrorCode(error);
      if (code !== undefined && REJECTED_APP_CHECK_CODES.has(code)) {
        throw new AppException(
          'APP_CHECK_FAILED',
          'App Check token rejected',
          HttpStatus.UNAUTHORIZED,
        );
      }
      throw this.unavailable('App Check verification', code);
    }
  }

  private idTokenFailure(code: string | undefined): AppException {
    if (code === DISABLED_USER) {
      return new AppException('ACCOUNT_SUSPENDED', 'Account is disabled', HttpStatus.FORBIDDEN);
    }
    const reason = code === undefined ? undefined : REJECTED_ID_TOKEN_REASONS[code];
    if (reason !== undefined) {
      return new AppException('UNAUTHENTICATED', 'ID token rejected', HttpStatus.UNAUTHORIZED, {
        reason,
      });
    }
    return this.unavailable('ID token verification', code);
  }

  private unavailable(what: string, code: string | undefined): AppException {
    // Only a short, known-shaped code is logged; anything else could carry token text.
    const safeCode = code !== undefined && /^[a-z-]+\/[a-z-]+$/.test(code) ? code : 'unknown';
    this.logger.warn({ firebaseErrorCode: safeCode }, `${what} failed`);
    return new AppException(
      'SERVICE_UNAVAILABLE',
      'Identity service unavailable',
      HttpStatus.SERVICE_UNAVAILABLE,
    );
  }
}

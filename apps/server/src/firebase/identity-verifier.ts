/**
 * Port for Firebase token checks so guards and services never touch `firebase-admin` directly and
 * tests can swap in a fake (`test/support/fake-identity-verifier.ts`).
 */

/** What the server trusts about a caller after its Firebase ID token is verified. */
export interface VerifiedIdentity {
  readonly uid: string;
  readonly email: string | undefined;
  readonly emailVerified: boolean;
  readonly signInProvider: string | undefined;
  /** The `admin` custom claim; only meaningful together with `ADMIN_UIDS` (ADR 0025). */
  readonly adminClaim: boolean;
  /** Token expiry (`exp`); the socket gateway disconnects at this time (realtime-events §2.3). */
  readonly expiresAt?: Date;
}

export interface VerifyIdTokenOptions {
  /** ADR 0025 rule 2: session, admin, dev, account deletion and socket handshake check revocation. */
  readonly checkRevoked: boolean;
}

export interface IdentityVerifier {
  /** Throws `AppException` (`UNAUTHENTICATED`, `ACCOUNT_SUSPENDED` or `SERVICE_UNAVAILABLE`). */
  verifyIdToken(token: string, options: VerifyIdTokenOptions): Promise<VerifiedIdentity>;
  /** Throws `AppException` (`APP_CHECK_FAILED` or `SERVICE_UNAVAILABLE`). */
  verifyAppCheckToken(token: string): Promise<void>;
}

export const IDENTITY_VERIFIER = Symbol('IDENTITY_VERIFIER');

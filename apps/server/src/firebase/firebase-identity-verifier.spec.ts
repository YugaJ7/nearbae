import { HttpStatus, Logger } from '@nestjs/common';

import { AppException } from '../common/errors/app-exception';
import { FirebaseIdentityVerifier } from './firebase-identity-verifier';

const TOKEN = 'eyJhbGciOiJSUzI1NiJ9.secret-token-body.signature';

function firebaseError(code: string): Error & { code: string } {
  return Object.assign(new Error(`firebase says ${code}`), { code });
}

function decodedToken(overrides: Record<string, unknown> = {}): Record<string, unknown> {
  return {
    uid: 'uid-1',
    email: 'aditi@abes.ac.in',
    email_verified: true,
    firebase: { sign_in_provider: 'google.com' },
    exp: 1_765_717_200,
    ...overrides,
  };
}

function build(
  verifyIdToken: jest.Mock = jest.fn().mockResolvedValue(decodedToken()),
  verifyToken: jest.Mock = jest.fn().mockResolvedValue({ appId: 'app', token: {} }),
): { verifier: FirebaseIdentityVerifier; verifyIdToken: jest.Mock; verifyToken: jest.Mock } {
  const verifier = new FirebaseIdentityVerifier({ verifyIdToken }, { verifyToken });
  return { verifier, verifyIdToken, verifyToken };
}

async function rejection(promise: Promise<unknown>): Promise<AppException> {
  try {
    await promise;
  } catch (error) {
    expect(error).toBeInstanceOf(AppException);
    return error as AppException;
  }
  throw new Error('expected a rejection');
}

describe('FirebaseIdentityVerifier', () => {
  let warn: jest.SpyInstance;

  beforeEach(() => {
    warn = jest.spyOn(Logger.prototype, 'warn').mockImplementation(() => undefined);
  });

  afterEach(() => {
    warn.mockRestore();
  });

  describe('verifyIdToken', () => {
    it('maps a decoded token to a VerifiedIdentity and passes checkRevoked through', async () => {
      const { verifier, verifyIdToken } = build(
        jest.fn().mockResolvedValue(decodedToken({ admin: true })),
      );

      await expect(verifier.verifyIdToken(TOKEN, { checkRevoked: true })).resolves.toEqual({
        uid: 'uid-1',
        email: 'aditi@abes.ac.in',
        emailVerified: true,
        signInProvider: 'google.com',
        adminClaim: true,
        expiresAt: new Date(1_765_717_200 * 1000),
      });
      expect(verifyIdToken).toHaveBeenCalledWith(TOKEN, true);
    });

    it('treats a missing email_verified or admin claim as false', async () => {
      const { verifier } = build(
        jest.fn().mockResolvedValue(decodedToken({ email_verified: undefined, email: undefined })),
      );

      await expect(verifier.verifyIdToken(TOKEN, { checkRevoked: false })).resolves.toMatchObject({
        email: undefined,
        emailVerified: false,
        adminClaim: false,
      });
    });

    it.each([
      ['auth/id-token-expired', 'token_expired'],
      ['auth/id-token-revoked', 'token_revoked'],
      ['auth/argument-error', 'token_invalid'],
      ['auth/invalid-id-token', 'token_invalid'],
      ['auth/user-not-found', 'user_not_found'],
    ])('rejects %s as 401 UNAUTHENTICATED (%s)', async (code, reason) => {
      const { verifier } = build(jest.fn().mockRejectedValue(firebaseError(code)));

      const error = await rejection(verifier.verifyIdToken(TOKEN, { checkRevoked: true }));
      expect(error.code).toBe('UNAUTHENTICATED');
      expect(error.getStatus()).toBe(HttpStatus.UNAUTHORIZED);
      expect(error.details).toEqual({ reason });
    });

    it('rejects a disabled Firebase user as 403 ACCOUNT_SUSPENDED', async () => {
      const { verifier } = build(jest.fn().mockRejectedValue(firebaseError('auth/user-disabled')));

      const error = await rejection(verifier.verifyIdToken(TOKEN, { checkRevoked: true }));
      expect(error.code).toBe('ACCOUNT_SUSPENDED');
      expect(error.getStatus()).toBe(HttpStatus.FORBIDDEN);
    });

    it('turns an unexpected failure into 503 SERVICE_UNAVAILABLE and logs only the code', async () => {
      const { verifier } = build(
        jest.fn().mockRejectedValue(firebaseError(`app/network-error ${TOKEN}`)),
      );

      const error = await rejection(verifier.verifyIdToken(TOKEN, { checkRevoked: true }));
      expect(error.code).toBe('SERVICE_UNAVAILABLE');
      expect(error.getStatus()).toBe(HttpStatus.SERVICE_UNAVAILABLE);
      expect(warn).toHaveBeenCalledTimes(1);
      expect(JSON.stringify(warn.mock.calls)).not.toContain('secret-token-body');
    });
  });

  describe('verifyAppCheckToken', () => {
    it('resolves for a valid App Check token', async () => {
      const { verifier, verifyToken } = build();

      await expect(verifier.verifyAppCheckToken(TOKEN)).resolves.toBeUndefined();
      expect(verifyToken).toHaveBeenCalledWith(TOKEN);
    });

    it.each(['app-check/app-check-token-expired', 'app-check/invalid-argument'])(
      'rejects %s as 401 APP_CHECK_FAILED',
      async (code) => {
        const { verifier } = build(undefined, jest.fn().mockRejectedValue(firebaseError(code)));

        const error = await rejection(verifier.verifyAppCheckToken(TOKEN));
        expect(error.code).toBe('APP_CHECK_FAILED');
        expect(error.getStatus()).toBe(HttpStatus.UNAUTHORIZED);
      },
    );

    it('turns an unexpected App Check failure into 503 without logging the token', async () => {
      const { verifier } = build(undefined, jest.fn().mockRejectedValue(new Error(TOKEN)));

      const error = await rejection(verifier.verifyAppCheckToken(TOKEN));
      expect(error.code).toBe('SERVICE_UNAVAILABLE');
      expect(JSON.stringify(warn.mock.calls)).not.toContain('secret-token-body');
    });
  });
});

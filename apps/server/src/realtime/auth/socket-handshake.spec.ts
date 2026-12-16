import { HttpStatus } from '@nestjs/common';

import { AppException } from '../../common/errors/app-exception';
import type { IdentityVerifier, VerifiedIdentity } from '../../firebase/identity-verifier';
import { storedUser } from '../../users/testing/user.fixtures';
import type { UsersRepository } from '../../users/users.repository';
import {
  clientIpFrom,
  HANDSHAKES_PER_IP_PER_MINUTE,
  SocketAuthError,
  SocketHandshakeAuthenticator,
} from './socket-handshake';

const IDENTITY: VerifiedIdentity = {
  uid: 'uid-1',
  email: 'a@b.c',
  emailVerified: true,
  signInProvider: 'google.com',
  adminClaim: false,
  expiresAt: new Date('2026-12-14T13:00:00Z'),
};

function setup(
  options: { enforce?: boolean; userStatus?: 'active' | 'suspended' | 'deleted' | null } = {},
) {
  let now = 1_000_000;
  const verifyIdToken = jest.fn<
    Promise<VerifiedIdentity>,
    Parameters<IdentityVerifier['verifyIdToken']>
  >();
  verifyIdToken.mockResolvedValue(IDENTITY);
  const verifyAppCheckToken = jest.fn<Promise<void>, [string]>();
  verifyAppCheckToken.mockResolvedValue(undefined);
  const verifier: IdentityVerifier = { verifyIdToken, verifyAppCheckToken };
  const status = options.userStatus === undefined ? 'active' : options.userStatus;
  const user = status === null ? null : storedUser({ status });
  const users = {
    findByFirebaseUid: jest.fn().mockResolvedValue(user),
  } as unknown as jest.Mocked<UsersRepository>;
  const auth = new SocketHandshakeAuthenticator(
    verifier,
    options.enforce ?? true,
    users,
    () => now,
  );
  return {
    auth,
    verifier: { verifyIdToken, verifyAppCheckToken },
    users,
    user,
    advance: (ms: number) => {
      now += ms;
    },
  };
}

const ok = { ip: '1.2.3.4', auth: { token: 'id-token', appCheck: 'ac-token' } };

async function codeOf(promise: Promise<unknown>): Promise<string> {
  try {
    await promise;
    return 'resolved';
  } catch (error: unknown) {
    return error instanceof SocketAuthError ? error.code : 'other';
  }
}

describe('SocketHandshakeAuthenticator', () => {
  it('accepts an active user, checking revocation and App Check', async () => {
    const { auth, verifier, user } = setup();
    await expect(auth.authenticate(ok)).resolves.toEqual({
      userId: user?._id.toHexString(),
      tokenExpiresAt: IDENTITY.expiresAt,
    });
    expect(verifier.verifyIdToken).toHaveBeenCalledWith('id-token', { checkRevoked: true });
    expect(verifier.verifyAppCheckToken).toHaveBeenCalledWith('ac-token');
  });

  it.each([
    ['no auth object', null],
    ['a non-object', 'token'],
    ['an empty token', { token: '' }],
    ['a non-string token', { token: 42 }],
    ['an oversized token', { token: 'x'.repeat(5000) }],
  ])('rejects %s as UNAUTHENTICATED without calling Firebase', async (_name, authPayload) => {
    const { auth, verifier } = setup();
    expect(await codeOf(auth.authenticate({ ip: '1.1.1.1', auth: authPayload }))).toBe(
      'UNAUTHENTICATED',
    );
    expect(verifier.verifyIdToken).not.toHaveBeenCalled();
  });

  it('maps an expired ID token to TOKEN_EXPIRED and other rejections to UNAUTHENTICATED', async () => {
    const { auth, verifier } = setup();
    verifier.verifyIdToken.mockRejectedValueOnce(
      new AppException('UNAUTHENTICATED', 'x', HttpStatus.UNAUTHORIZED, {
        reason: 'token_expired',
      }),
    );
    expect(await codeOf(auth.authenticate(ok))).toBe('TOKEN_EXPIRED');
    verifier.verifyIdToken.mockRejectedValueOnce(
      new AppException('UNAUTHENTICATED', 'x', HttpStatus.UNAUTHORIZED, { reason: 'revoked' }),
    );
    expect(await codeOf(auth.authenticate(ok))).toBe('UNAUTHENTICATED');
  });

  it('passes through ACCOUNT_SUSPENDED and SERVICE_UNAVAILABLE from the verifier', async () => {
    const { auth, verifier } = setup();
    verifier.verifyIdToken.mockRejectedValueOnce(
      new AppException('ACCOUNT_SUSPENDED', 'x', HttpStatus.FORBIDDEN),
    );
    expect(await codeOf(auth.authenticate(ok))).toBe('ACCOUNT_SUSPENDED');
    verifier.verifyIdToken.mockRejectedValueOnce(
      new AppException('SERVICE_UNAVAILABLE', 'x', HttpStatus.SERVICE_UNAVAILABLE),
    );
    expect(await codeOf(auth.authenticate(ok))).toBe('SERVICE_UNAVAILABLE');
  });

  it('maps unknown verifier failures to SERVICE_UNAVAILABLE and other app codes to UNAUTHENTICATED', async () => {
    const { auth, verifier } = setup();
    verifier.verifyIdToken.mockRejectedValueOnce(new Error('boom'));
    expect(await codeOf(auth.authenticate(ok))).toBe('SERVICE_UNAVAILABLE');
    verifier.verifyIdToken.mockRejectedValueOnce(
      new AppException('FORBIDDEN', 'x', HttpStatus.FORBIDDEN),
    );
    expect(await codeOf(auth.authenticate(ok))).toBe('UNAUTHENTICATED');
  });

  it('requires App Check when enforced', async () => {
    const { auth, verifier } = setup();
    expect(await codeOf(auth.authenticate({ ip: '1.1.1.1', auth: { token: 't' } }))).toBe(
      'APP_CHECK_FAILED',
    );
    verifier.verifyAppCheckToken.mockRejectedValueOnce(
      new AppException('APP_CHECK_FAILED', 'x', HttpStatus.UNAUTHORIZED),
    );
    expect(await codeOf(auth.authenticate(ok))).toBe('APP_CHECK_FAILED');
  });

  it('skips App Check only when enforcement is off', async () => {
    const { auth, verifier } = setup({ enforce: false });
    await expect(auth.authenticate({ ip: '1.1.1.1', auth: { token: 't' } })).resolves.toBeDefined();
    expect(verifier.verifyAppCheckToken).not.toHaveBeenCalled();
  });

  it.each([
    [null, 'UNAUTHENTICATED'],
    ['suspended', 'ACCOUNT_SUSPENDED'],
    ['deleted', 'ACCOUNT_DELETED'],
  ] as const)('rejects user status %p with %p', async (status, code) => {
    const { auth } = setup({ userStatus: status });
    expect(await codeOf(auth.authenticate(ok))).toBe(code);
  });

  it('throttles an IP after 60 handshakes a minute, before verifying tokens', async () => {
    const { auth, verifier, advance } = setup();
    for (let i = 0; i < HANDSHAKES_PER_IP_PER_MINUTE; i += 1) {
      await auth.authenticate(ok);
    }
    expect(await codeOf(auth.authenticate(ok))).toBe('THROTTLED');
    expect(verifier.verifyIdToken).toHaveBeenCalledTimes(HANDSHAKES_PER_IP_PER_MINUTE);
    // Another IP is unaffected; the window resets after a minute.
    await expect(auth.authenticate({ ...ok, ip: '5.6.7.8' })).resolves.toBeDefined();
    advance(60_000);
    await expect(auth.authenticate(ok)).resolves.toBeDefined();
  });

  it('keeps tracking bounded when many IPs connect', async () => {
    const { auth, advance } = setup();
    for (let i = 0; i < 10_001; i += 1) {
      await auth.authenticate({ ...ok, ip: `10.0.${Math.floor(i / 256)}.${i % 256}` });
    }
    advance(60_000);
    await expect(auth.authenticate({ ...ok, ip: '9.9.9.9' })).resolves.toBeDefined();
  });
});

describe('clientIpFrom', () => {
  it('uses the last X-Forwarded-For entry (trust proxy = 1)', () => {
    expect(clientIpFrom({ 'x-forwarded-for': 'spoofed, 203.0.113.9' }, '10.0.0.1')).toBe(
      '203.0.113.9',
    );
    expect(clientIpFrom({ 'x-forwarded-for': ['a', 'b, 198.51.100.2'] }, undefined)).toBe(
      '198.51.100.2',
    );
  });

  it('falls back to the socket address, then to "unknown"', () => {
    expect(clientIpFrom({}, '10.0.0.1')).toBe('10.0.0.1');
    expect(clientIpFrom({ 'x-forwarded-for': ' ' }, undefined)).toBe('unknown');
  });
});

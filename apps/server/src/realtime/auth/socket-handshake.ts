import { Inject, Injectable, Logger } from '@nestjs/common';
import { InjectModel } from '@nestjs/mongoose';
import type { Model } from 'mongoose';

import { APP_CHECK_ENFORCE } from '../../auth/app-check.guard';
import { AppException } from '../../common/errors/app-exception';
import { IDENTITY_VERIFIER, type IdentityVerifier } from '../../firebase/identity-verifier';
import { GROUP_MODEL, type Group } from '../../groups/group.schema';
import type { User } from '../../users/user.schema';
import { UsersRepository } from '../../users/users.repository';

/** `connect_error` codes the client acts on (realtime-events §2.2). */
export type SocketAuthErrorCode =
  | 'THROTTLED'
  | 'UNAUTHENTICATED'
  | 'TOKEN_EXPIRED'
  | 'APP_CHECK_FAILED'
  | 'ACCOUNT_SUSPENDED'
  | 'ACCOUNT_DELETED'
  | 'SERVICE_UNAVAILABLE';

/** Thrown by {@link SocketHandshakeAuthenticator}; the gateway turns it into a `connect_error`. */
export class SocketAuthError extends Error {
  constructor(readonly code: SocketAuthErrorCode) {
    super(code);
    this.name = 'SocketAuthError';
  }
}

export interface HandshakeInput {
  /** Client IP as resolved by {@link clientIpFrom}. */
  readonly ip: string;
  /** `socket.handshake.auth`, untrusted. */
  readonly auth: unknown;
}

export interface AuthenticatedSocketUser {
  /** `users._id` hex; rooms are `user:{userId}`. */
  readonly userId: string;
  /** When the ID token expires; the gateway emits `session.revoked {token_expired}` then. */
  readonly tokenExpiresAt: Date | undefined;
  /**
   * The user's active group, joined as `group:{id}` at connect (ADR 0034 #14); `null` when
   * `users.activeGroupId` is stale (the group is gone or the user is no longer an active member).
   */
  readonly activeGroupId: string | null;
}

/** 60 handshakes per minute per IP, before any token work (ADR 0025 #5, campus NAT sized). */
export const HANDSHAKES_PER_IP_PER_MINUTE = 60;
const WINDOW_MS = 60_000;
const MAX_TRACKED_IPS = 10_000;
const MAX_TOKEN_LENGTH = 4096;

export const HANDSHAKE_CLOCK = Symbol('HANDSHAKE_CLOCK');
export type Clock = () => number;

/**
 * Client IP for the handshake limit. Express runs with `trust proxy = 1` (Render's single hop), so
 * the trusted address is the **last** `X-Forwarded-For` entry; earlier entries are client-supplied.
 */
export function clientIpFrom(
  headers: Readonly<Record<string, string | string[] | undefined>>,
  remoteAddress: string | undefined,
): string {
  const raw = headers['x-forwarded-for'];
  const value = Array.isArray(raw) ? raw[raw.length - 1] : raw;
  const last = value?.split(',').pop()?.trim();
  if (last !== undefined && last.length > 0) {
    return last;
  }
  return remoteAddress ?? 'unknown';
}

/**
 * Socket.IO handshake checks, in the order of realtime-events §2.2:
 * 0. per-IP limit (before any token work); 1. ID token with `checkRevoked = true` (ADR 0025 #2);
 * 2. App Check when enforced; 3. the user exists and is `active`. A stale `activeGroupId` is
 * dropped, so the socket never joins a dead group room. The per-user limit of 3 sockets lives in
 * {@link SocketConnectionRegistry}.
 */
@Injectable()
export class SocketHandshakeAuthenticator {
  private readonly logger = new Logger(SocketHandshakeAuthenticator.name);
  private readonly attempts = new Map<string, { windowStart: number; count: number }>();

  constructor(
    @Inject(IDENTITY_VERIFIER) private readonly verifier: IdentityVerifier,
    @Inject(APP_CHECK_ENFORCE) private readonly enforceAppCheck: boolean,
    private readonly users: UsersRepository,
    @Inject(HANDSHAKE_CLOCK) private readonly now: Clock,
    @InjectModel(GROUP_MODEL) private readonly groups: Model<Group>,
  ) {}

  async authenticate(input: HandshakeInput): Promise<AuthenticatedSocketUser> {
    this.consumeIpAttempt(input.ip);
    const { token, appCheck } = readAuth(input.auth);
    if (token === undefined) {
      throw new SocketAuthError('UNAUTHENTICATED');
    }

    const identity = await this.verify(() =>
      this.verifier.verifyIdToken(token, { checkRevoked: true }),
    );
    if (this.enforceAppCheck) {
      if (appCheck === undefined) {
        throw new SocketAuthError('APP_CHECK_FAILED');
      }
      await this.verify(() => this.verifier.verifyAppCheckToken(appCheck));
    }

    const user = await this.users.findByFirebaseUid(identity.uid);
    if (user === null) {
      // No profile yet: the app must call POST /v1/auth/session first.
      throw new SocketAuthError('UNAUTHENTICATED');
    }
    if (user.status === 'suspended') {
      throw new SocketAuthError('ACCOUNT_SUSPENDED');
    }
    if (user.status !== 'active') {
      throw new SocketAuthError('ACCOUNT_DELETED');
    }
    return {
      userId: user._id.toHexString(),
      tokenExpiresAt: identity.expiresAt,
      activeGroupId: await this.liveGroupIdOf(user),
    };
  }

  /** `users.activeGroupId` only while that group exists with the user as an active member. */
  private async liveGroupIdOf(user: User): Promise<string | null> {
    const groupId = user.activeGroupId ?? null;
    if (groupId === null) return null;
    const live = await this.groups
      .exists({ _id: groupId, members: { $elemMatch: { userId: user._id, state: 'active' } } })
      .exec();
    if (live !== null) return groupId.toHexString();
    this.logger.warn(
      { userId: user._id.toHexString(), groupId: groupId.toHexString() },
      'Stale activeGroupId ignored at handshake',
    );
    return null;
  }

  private consumeIpAttempt(ip: string): void {
    const now = this.now();
    const entry = this.attempts.get(ip);
    if (entry === undefined || now - entry.windowStart >= WINDOW_MS) {
      if (entry === undefined && this.attempts.size >= MAX_TRACKED_IPS) {
        this.evictExpired(now);
      }
      this.attempts.set(ip, { windowStart: now, count: 1 });
      return;
    }
    if (entry.count >= HANDSHAKES_PER_IP_PER_MINUTE) {
      throw new SocketAuthError('THROTTLED');
    }
    this.attempts.set(ip, { windowStart: entry.windowStart, count: entry.count + 1 });
  }

  private evictExpired(now: number): void {
    for (const [ip, entry] of this.attempts) {
      if (now - entry.windowStart >= WINDOW_MS) {
        this.attempts.delete(ip);
      }
    }
    // Still full (attack across many IPs): drop the oldest windows so memory stays bounded.
    while (this.attempts.size >= MAX_TRACKED_IPS) {
      const oldest = this.attempts.keys().next().value;
      if (oldest === undefined) {
        return;
      }
      this.attempts.delete(oldest);
    }
  }

  private async verify<T>(call: () => Promise<T>): Promise<T> {
    try {
      return await call();
    } catch (error: unknown) {
      throw toSocketAuthError(error);
    }
  }
}

function readAuth(auth: unknown): { token?: string; appCheck?: string } {
  if (typeof auth !== 'object' || auth === null) {
    return {};
  }
  const record = auth as Record<string, unknown>;
  return { token: boundedString(record.token), appCheck: boundedString(record.appCheck) };
}

function boundedString(value: unknown): string | undefined {
  return typeof value === 'string' && value.length > 0 && value.length <= MAX_TOKEN_LENGTH
    ? value
    : undefined;
}

function toSocketAuthError(error: unknown): SocketAuthError {
  if (!(error instanceof AppException)) {
    return new SocketAuthError('SERVICE_UNAVAILABLE');
  }
  switch (error.code) {
    case 'APP_CHECK_FAILED':
    case 'ACCOUNT_SUSPENDED':
    case 'SERVICE_UNAVAILABLE':
      return new SocketAuthError(error.code);
    case 'UNAUTHENTICATED':
      return new SocketAuthError(
        error.details.reason === 'token_expired' ? 'TOKEN_EXPIRED' : 'UNAUTHENTICATED',
      );
    default:
      return new SocketAuthError('UNAUTHENTICATED');
  }
}

/**
 * Membership-verification core (ADR 0024, 0025 #11, 0019 #10, 0030 #6). Implemented by Claude in
 * `circle-verification.service.ts`; the circles service only calls this port and never re-implements its rules.
 */
export const CIRCLE_VERIFICATION = Symbol('CIRCLE_VERIFICATION');

export interface InviteTarget {
  readonly inviteCode: string;
}

export interface CircleVerification {
  /** New random 8-char Crockford base32 invite code (uppercase). */
  generateInviteCode(): string;

  /**
   * Checks an invite code typed by `userId` against `circle` (`null` = no circle has that code).
   * Throws 429 `INVITE_ATTEMPTS_LOCKED` while the user is locked out (10 failures per hour, shared by preview and
   * join), and 404 `CIRCLE_CODE_INVALID` on a wrong or unknown code (the failure is counted). Resolves on a match.
   */
  checkInviteCode(userId: string, circle: InviteTarget | null, providedCode: string): Promise<void>;

  /** Normalises user input (trim, uppercase, Crockford aliases) for lookups; `null` if it cannot be a code. */
  normalizeInviteCode(raw: string): string | null;

  /** Throws 403 `WOMEN_ONLY_NOT_ALLOWED` unless the circle is open or the user's gender is `female`. */
  assertCanJoin(gender: string | null | undefined, circle: { readonly womenOnly: boolean }): void;

  /** Throws 429 `THROTTLED` when `userId` already created 3 circles in the last 24 h. */
  assertCanCreateCircle(userId: string): Promise<void>;

  /**
   * The lowercased domain of a verified email that may auto-verify membership, or `null`
   * (unverified email, malformed email, or a public webmail domain from `appConfig.freeMailDomains`).
   */
  verifiedEmailDomain(
    email: string | null | undefined,
    emailVerified: boolean,
  ): Promise<string | null>;
}

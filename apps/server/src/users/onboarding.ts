import type { User } from './user.schema';

/** OpenAPI `OnboardingFlags`: what the app must still ask for before Home. */
export interface OnboardingFlags {
  readonly legal: boolean;
  readonly profile: boolean;
  readonly circle: boolean;
}

export interface CurrentLegalVersions {
  readonly termsVersion: string;
  readonly privacyVersion: string;
}

/** True when the user has not accepted the current terms and privacy versions (+ 18+). */
export function needsLegalAcceptance(
  user: Pick<User, 'legal'>,
  current: CurrentLegalVersions,
): boolean {
  return (
    user.legal?.termsVersion !== current.termsVersion ||
    user.legal.privacyVersion !== current.privacyVersion
  );
}

/**
 * `circle` reflects verified membership honestly; the app ignores it until Phase 3 (ADR 0028 item 1).
 */
export function onboardingFlags(
  user: Pick<User, 'legal' | 'name' | 'gender'>,
  current: CurrentLegalVersions,
  hasVerifiedCircle: boolean,
): OnboardingFlags {
  return {
    legal: needsLegalAcceptance(user, current),
    profile: user.name === undefined || user.name.length === 0 || user.gender === undefined,
    circle: !hasVerifiedCircle,
  };
}

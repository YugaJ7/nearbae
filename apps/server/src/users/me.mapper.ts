import type { MeDto } from './me.dto';
import type { User } from './user.schema';

/** Facts about the user that live in other collections (circles, intents). */
export interface MeContext {
  /** Verified member of ≥ 1 circle; always false until the circles module (Phase 3). */
  readonly verified: boolean;
  /** Always null until the intents module (Phase 4). */
  readonly activeIntentId: string | null;
}

export const NO_ME_CONTEXT: MeContext = { verified: false, activeIntentId: null };

/**
 * Maps a stored user to OpenAPI `Me`. Only for the user's own responses: it contains the email and
 * UPI ID. Throws if called for a soft-deleted user (no email), which never has a session.
 */
export function toMe(user: User, context: MeContext): MeDto {
  if (user.email === undefined) {
    throw new Error('toMe called for a user without an email');
  }
  const { notifications, womenOnlyRadar, verifiedOnly, theme } = user.settings;
  return {
    id: user._id.toHexString(),
    email: user.email,
    emailDomain: user.emailDomain,
    name: user.name ?? null,
    gender: user.gender ?? null,
    avatar: { type: user.avatar.type, value: user.avatar.value },
    upiId: user.upiId ?? null,
    stats: {
      ratingUp: user.stats.ratingUp,
      ratingDown: user.stats.ratingDown,
      ordersPooled: user.stats.ordersPooled,
      feesSavedInr: user.stats.feesSavedInr,
    },
    settings: {
      notifications: {
        nearby_orders: notifications.nearby_orders,
        requests: notifications.requests,
        order_updates: notifications.order_updates,
        order_runs: notifications.order_runs,
        messages: notifications.messages,
      },
      womenOnlyRadar,
      verifiedOnly,
      theme,
    },
    legal:
      user.legal === undefined
        ? null
        : {
            termsVersion: user.legal.termsVersion,
            privacyVersion: user.legal.privacyVersion,
            acceptedAt: user.legal.acceptedAt.toISOString(),
            ageConfirmedAt: user.legal.ageConfirmedAt.toISOString(),
          },
    status: user.status,
    verified: context.verified,
    activeGroupId: user.activeGroupId?.toHexString() ?? null,
    activeIntentId: context.activeIntentId,
    createdAt: user.createdAt.toISOString(),
  };
}

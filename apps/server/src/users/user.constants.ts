/** Canonical user enums and limits (docs/data-model.md §1, §2.1; OpenAPI `Me`, `UpdateMeRequest`). */

export const USER_STATUSES = ['active', 'suspended', 'deleted'] as const;
export type UserStatus = (typeof USER_STATUSES)[number];

export const GENDERS = ['female', 'male', 'other', 'prefer_not'] as const;
export type Gender = (typeof GENDERS)[number];

export const AVATAR_TYPES = ['initial', 'preset'] as const;
export type AvatarType = (typeof AVATAR_TYPES)[number];

export const THEME_PREFERENCES = ['system', 'light', 'dark'] as const;
export type ThemePreference = (typeof THEME_PREFERENCES)[number];

/** `initial` avatar colour ids, mapped to design tokens by the app (ADR 0028 item 6). */
export const AVATAR_COLOR_IDS = ['blue', 'amber', 'teal', 'coral', 'neutral'] as const;
export type AvatarColorId = (typeof AVATAR_COLOR_IDS)[number];

export const NOTIFICATION_CATEGORIES = [
  'nearby_orders',
  'requests',
  'order_updates',
  'order_runs',
  'messages',
] as const;
export type NotificationCategory = (typeof NOTIFICATION_CATEGORIES)[number];

export const NAME_MAX_LENGTH = 40;
export const UPI_ID_MAX_LENGTH = 60;
export const AVATAR_VALUE_MAX_LENGTH = 32;
export const EMAIL_MAX_LENGTH = 254;
export const UPI_ID_PATTERN = /^[\w.-]{2,256}@[a-zA-Z]{2,64}$/;

/**
 * Starting colour for a new user's initial avatar, spread across the palette by uid so a circle's
 * avatars are not all one colour. Stable for a uid; the user can change it during profile setup.
 */
export function defaultAvatarColor(firebaseUid: string): AvatarColorId {
  let hash = 0;
  for (const char of firebaseUid) {
    hash = (hash * 31 + char.charCodeAt(0)) >>> 0;
  }
  return AVATAR_COLOR_IDS[hash % AVATAR_COLOR_IDS.length] ?? 'blue';
}

/** `aditi@ABES.ac.in ` → `{ email: 'aditi@abes.ac.in', emailDomain: 'abes.ac.in' }`; `undefined` if malformed. */
export function normalizeEmail(
  raw: string,
): { readonly email: string; readonly emailDomain: string } | undefined {
  const email = raw.trim().toLowerCase();
  const at = email.lastIndexOf('@');
  if (at <= 0 || at === email.length - 1 || email.length > EMAIL_MAX_LENGTH) {
    return undefined;
  }
  return { email, emailDomain: email.slice(at + 1) };
}

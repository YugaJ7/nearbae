import { randomInt, timingSafeEqual } from 'node:crypto';

/** Crockford base32 without I, L, O, U. */
export const INVITE_CODE_ALPHABET = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';
export const INVITE_CODE_LENGTH = 8;

const VALID = new RegExp(`^[${INVITE_CODE_ALPHABET}]{${INVITE_CODE_LENGTH}}$`);

export function generateInviteCode(): string {
  let code = '';
  for (let i = 0; i < INVITE_CODE_LENGTH; i += 1) {
    code += INVITE_CODE_ALPHABET.charAt(randomInt(INVITE_CODE_ALPHABET.length));
  }
  return code;
}

/** Trim, drop spaces/hyphens, uppercase, map Crockford aliases (I/L → 1, O → 0). `null` if not a code. */
export function normalizeInviteCode(raw: string): string | null {
  const code = raw
    .trim()
    .replace(/[\s-]/g, '')
    .toUpperCase()
    .replace(/[IL]/g, '1')
    .replace(/O/g, '0');
  return VALID.test(code) ? code : null;
}

/** Constant-time comparison of a normalised code with the stored one. */
export function inviteCodesMatch(normalized: string, stored: string): boolean {
  const a = Buffer.from(normalized);
  const b = Buffer.from(stored);
  return a.length === b.length && timingSafeEqual(a, b);
}

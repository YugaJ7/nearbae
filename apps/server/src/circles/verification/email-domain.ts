/** Public webmail domains that never auto-verify (ADR 0024 #2). `yahoo.*` is matched by prefix. */
export const FREE_MAIL_DOMAINS: readonly string[] = [
  'gmail.com',
  'googlemail.com',
  'ymail.com',
  'rediffmail.com',
  'outlook.com',
  'hotmail.com',
  'live.com',
  'msn.com',
  'icloud.com',
  'me.com',
  'proton.me',
  'protonmail.com',
  'aol.com',
  'zoho.com',
  'gmx.com',
  'mail.com',
  'yandex.com',
];

export const EMAIL_DOMAIN_PATTERN =
  /^(?=.{3,253}$)([a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,63}$/;

export function isFreeMailDomain(
  domain: string,
  freeMailDomains: readonly string[] = FREE_MAIL_DOMAINS,
): boolean {
  return freeMailDomains.includes(domain) || domain === 'yahoo.com' || domain.startsWith('yahoo.');
}

/**
 * Lowercased domain of a verified, well-formed email that is not public webmail; otherwise `null`.
 * Circles match it by exact equality, so `evil-abes.ac.in` or `abes.ac.in.evil.com` never match `abes.ac.in`.
 */
export function verifiedInstitutionalDomain(
  email: string | null | undefined,
  emailVerified: boolean,
  freeMailDomains: readonly string[] = FREE_MAIL_DOMAINS,
): string | null {
  if (!emailVerified || !email) return null;
  const normalized = email.trim().toLowerCase();
  const at = normalized.indexOf('@');
  if (at <= 0 || at !== normalized.lastIndexOf('@')) return null;
  const domain = normalized.slice(at + 1);
  if (!EMAIL_DOMAIN_PATTERN.test(domain)) return null;
  return isFreeMailDomain(domain, freeMailDomains) ? null : domain;
}

/// Validates whether [raw] is a syntactically plausible email address.
///
/// Trims surrounding whitespace and requires:
/// - total length between 1 and 254 characters,
/// - no internal whitespace,
/// - exactly one `@` separating a non-empty local part and a domain,
/// - a domain containing at least one `.` with non-empty labels.
bool isValidEmail(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty || trimmed.length > 254) return false;
  if (trimmed.contains(RegExp(r'\s'))) return false;

  final atIndex = trimmed.indexOf('@');
  if (atIndex <= 0) return false;
  if (trimmed.indexOf('@', atIndex + 1) != -1) return false;

  final domain = trimmed.substring(atIndex + 1);
  if (domain.isEmpty || !domain.contains('.')) return false;
  if (domain.startsWith('.') || domain.endsWith('.')) return false;
  if (domain.contains('..')) return false;

  return true;
}

/// Maximum allowed length of a trimmed display name.
const int nameMaxLength = 40;

/// Maximum allowed length of a trimmed UPI ID.
const int upiIdMaxLength = 60;

/// Pattern matching a valid UPI ID (`<local>@<handle>`).
final RegExp upiIdPattern = RegExp(r'^[\w.-]{2,256}@[a-zA-Z]{2,64}$');

/// Validation errors for the display name field.
enum NameError {
  /// The trimmed name is empty.
  required,

  /// The trimmed name exceeds [nameMaxLength] characters.
  tooLong,
}

/// Validation errors for the optional UPI ID field.
enum UpiError {
  /// The trimmed UPI ID exceeds [upiIdMaxLength] or fails [upiIdPattern].
  invalid,
}

/// Validates [raw] as a display name after trimming whitespace.
NameError? validateName(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return NameError.required;
  if (trimmed.length > nameMaxLength) return NameError.tooLong;
  return null;
}

/// Validates [raw] as an optional UPI ID after trimming whitespace.
///
/// Returns `null` when [raw] is empty after trimming.
UpiError? validateUpiId(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return null;
  if (trimmed.length > upiIdMaxLength || !upiIdPattern.hasMatch(trimmed)) {
    return UpiError.invalid;
  }
  return null;
}

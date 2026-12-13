import 'package:meta/meta.dart';

/// Gender options accepted by the profile API (`apps/server/src/users/user.constants.ts`).
enum ProfileGender {
  /// Female.
  female('female'),

  /// Male.
  male('male'),

  /// Other.
  other('other'),

  /// Prefer not to say.
  preferNot('prefer_not');

  new(this.apiValue);

  /// Canonical wire value sent to the server.
  final String apiValue;
}

/// Initial-avatar colour identifiers accepted by the profile API.
enum AvatarColorId {
  /// Accent blue.
  blue,

  /// Warm amber.
  amber,

  /// Brand teal.
  teal,

  /// Illustration coral.
  coral,

  /// Neutral grey.
  neutral;

  /// Canonical wire value sent to the server.
  String get apiValue => name;
}

/// Validated profile payload produced by the profile setup form.
@immutable
final class ProfileDraft {
  /// Creates an immutable [ProfileDraft].
  const new({
    required this.name,
    required this.gender,
    required this.avatarColor,
    this.upiId,
  });

  /// Trimmed display name (1–40 characters).
  final String name;

  /// Selected gender option.
  final ProfileGender gender;

  /// Selected initial-avatar colour.
  final AvatarColorId avatarColor;

  /// Optional trimmed UPI ID, or `null` when left blank.
  final String? upiId;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProfileDraft &&
          name == other.name &&
          gender == other.gender &&
          avatarColor == other.avatarColor &&
          upiId == other.upiId);

  @override
  int get hashCode => Object.hash(name, gender, avatarColor, upiId);
}

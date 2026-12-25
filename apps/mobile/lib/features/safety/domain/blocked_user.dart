import 'package:meta/meta.dart';
import 'package:nearbae/features/profile/domain/profile_draft.dart';

/// Someone the signed-in user has blocked.
@immutable
final class BlockedUser {
  /// Creates a [BlockedUser].
  const new({required this.id, required this.name, this.avatarColor});

  final String id;
  final String name;
  final AvatarColorId? avatarColor;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BlockedUser &&
          id == other.id &&
          name == other.name &&
          avatarColor == other.avatarColor);

  @override
  int get hashCode => Object.hash(id, name, avatarColor);
}

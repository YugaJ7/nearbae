import 'package:nearbae/features/profile/domain/profile_draft.dart';
import 'package:nearbae_design_system/nearbae_design_system.dart';

/// Maps a stored avatar colour to its design-system colour.
extension AvatarColorIdView on AvatarColorId {
  /// Design-system colour of this id.
  NbAvatarColor toNbColor() => switch (this) {
    AvatarColorId.blue => NbAvatarColor.blue,
    AvatarColorId.amber => NbAvatarColor.amber,
    AvatarColorId.teal => NbAvatarColor.teal,
    AvatarColorId.coral => NbAvatarColor.coral,
    AvatarColorId.neutral => NbAvatarColor.neutral,
  };
}

/// Maps a picked design-system colour back to its stored id.
extension NbAvatarColorId on NbAvatarColor {
  /// Stored id of this colour.
  AvatarColorId toColorId() => switch (this) {
    NbAvatarColor.blue => AvatarColorId.blue,
    NbAvatarColor.amber => AvatarColorId.amber,
    NbAvatarColor.teal => AvatarColorId.teal,
    NbAvatarColor.coral => AvatarColorId.coral,
    NbAvatarColor.neutral => AvatarColorId.neutral,
  };
}

// Freezed redirecting factory constructors require the class name.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:nearbae/features/group/domain/group.dart';

part 'group_change.freezed.dart';

/// A realtime change to one group (`group.updated`, realtime-events §3.5).
///
/// A change is a signal, not state to apply: a newer [version] means "refetch
/// the REST snapshot", and [deleted] means the group closed and is gone.
@freezed
abstract class GroupChange with _$GroupChange {
  /// Creates a [GroupChange].
  const factory GroupChange({
    required String groupId,
    required int version,

    /// `true` when the group closed; the server has deleted it.
    @Default(false) bool deleted,

    /// Why the group closed, when [deleted] and the reason is known.
    GroupCloseReason? closeReason,

    /// The signed-in user's post-order rating prompt, set when the group
    /// closed as [GroupCloseReason.completed].
    String? ratingPromptId,
  }) = _GroupChange;
}

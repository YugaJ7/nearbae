import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/intent/domain/intent.dart';

/// Domain contract for posting, reading, editing, renewing, and stopping
/// the signed-in user's live intent.
abstract interface class IntentRepository {
  /// Posts a new 30-minute live intent.
  Future<Result<LiveIntent, AppFailure>> create(IntentDraft draft);

  /// Returns the user's active live intent, or `null` when none is active.
  Future<Result<LiveIntent?, AppFailure>> current();

  /// Updates an active live intent [id] with [draft].
  ///
  /// Coordinates are sent only when [moveLocation] is `true`.
  Future<Result<LiveIntent, AppFailure>> update(
    String id,
    IntentDraft draft, {
    bool moveLocation = false,
  });

  /// Updates only the scan radius of an active live intent [id].
  ///
  /// Never sends location coordinates (not subject to location-write
  /// throttling).
  Future<Result<LiveIntent, AppFailure>> setRadius(String id, RadiusM radiusM);

  /// Cancels an active live intent [id].
  Future<Result<void, AppFailure>> stop(String id);

  /// Extends an active live intent [id] by 30 minutes.
  Future<Result<LiveIntent, AppFailure>> renew(String id);
}

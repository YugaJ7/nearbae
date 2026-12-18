import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/match/domain/match_group.dart';

/// Repository for fetching matched group details.
abstract interface class MatchRepository {
  /// Loads the group snapshot for [groupId].
  Future<Result<MatchGroup, AppFailure>> getGroup(String groupId);
}

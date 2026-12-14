import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/circles/domain/circle.dart';
import 'package:nearbae/features/circles/domain/geo_point.dart';

/// Domain contract for discovering, creating, joining and managing circles.
abstract interface class CirclesRepository {
  /// Searches circles by optional text [query] and/or [near] position.
  Future<Result<List<Circle>, AppFailure>> search({
    String? query,
    GeoPoint? near,
  });

  /// Lists circles where the signed-in user is a verified member.
  Future<Result<List<MyCircle>, AppFailure>> mine();

  /// Creates a new circle with the signed-in user as its admin.
  Future<Result<MyCircle, AppFailure>> create(NewCircle draft);

  /// Previews a circle from an invite [code].
  Future<Result<Circle, AppFailure>> preview(String code);

  /// Joins [circleId] using its invite [code].
  Future<Result<MyCircle, AppFailure>> join(String circleId, String code);

  /// Auto-joins circles matching the signed-in user's verified email domain.
  Future<Result<List<MyCircle>, AppFailure>> joinByEmail();

  /// Leaves [circleId].
  Future<Result<void, AppFailure>> leave(String circleId);

  /// Fetches the shareable invite link for [circleId].
  Future<Result<InviteLink, AppFailure>> inviteLink(String circleId);
}

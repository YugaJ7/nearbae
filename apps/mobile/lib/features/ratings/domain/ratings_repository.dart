import 'package:nearbae/core/errors/app_failure.dart';
import 'package:nearbae/core/errors/result.dart';
import 'package:nearbae/features/ratings/domain/rating_prompt.dart';

/// Contract for fetching, submitting, and skipping post-order rating prompts.
abstract interface class RatingsRepository {
  /// Fetches open post-order rating prompts for the signed-in user.
  Future<Result<List<RatingPrompt>, AppFailure>> listPrompts();

  /// Submits ratings for [promptId] and dismisses the prompt.
  Future<Result<void, AppFailure>> submitRatings({
    required String promptId,
    required List<MemberRatingInput> ratings,
  });

  /// Skips and deletes [promptId] without submitting ratings.
  Future<Result<void, AppFailure>> skipPrompt(String promptId);
}

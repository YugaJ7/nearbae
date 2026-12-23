import 'package:nearbae/features/intent/data/intent_mapper.dart';
import 'package:nearbae/features/ratings/domain/rating_prompt.dart';
import 'package:nearbae/features/session/data/session_mapper.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

/// Maps [api.RatingPromptTarget] to domain [RatingTarget].
extension ApiRatingPromptTargetMapper on api.RatingPromptTarget {
  /// Converts this API target into a domain [RatingTarget].
  RatingTarget toDomain() => RatingTarget(
    userId: userId.value,
    firstName: firstName,
    avatarColor: avatar.toDomainColor(),
  );
}

/// Maps [api.RatingPrompt] to domain [RatingPrompt].
extension ApiRatingPromptMapper on api.RatingPrompt {
  /// Converts this API prompt into a domain [RatingPrompt].
  RatingPrompt toDomain() => RatingPrompt(
    id: id.value,
    orderRef: orderRef,
    platform: platform.toDomain(),
    closedAt: closedAt,
    expiresAt: expiresAt,
    targets: [for (final target in targets) target.toDomain()],
  );
}

/// Maps domain [RatingTag] to API [api.RatingTag].
extension RatingTagApiMapper on RatingTag {
  /// Converts this domain tag into its generated API equivalent.
  api.RatingTag toApi() => switch (this) {
    RatingTag.paidOnTime => api.RatingTag.paidOnTime,
    RatingTag.easyHandover => api.RatingTag.easyHandover,
    RatingTag.friendly => api.RatingTag.friendly,
  };
}

/// Maps domain [MemberRatingInput] to API [api.RatingsRequestRatingsItem].
extension MemberRatingInputApiMapper on MemberRatingInput {
  /// Converts this rating input into an API request item.
  ///
  /// Tags are only sent for positive ratings when at least one tag is chosen.
  api.RatingsRequestRatingsItem toApi() => api.RatingsRequestRatingsItem(
    toUserId: api.ObjectId(toUserId),
    positive: positive,
    tags: positive && tags.isNotEmpty
        ? [for (final tag in tags) tag.toApi()]
        : null,
  );
}

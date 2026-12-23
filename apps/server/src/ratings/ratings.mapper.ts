import type { RatingPrompt } from './rating-prompt.schema';
import type { RatingPromptDto } from './ratings.dto';

/** Maps a `RatingPrompt` document to `RatingPromptDto`. */
export function toRatingPromptDto(doc: RatingPrompt): RatingPromptDto {
  return {
    id: doc._id.toHexString(),
    orderRef: doc.orderRef,
    platform: doc.platform,
    closedAt: doc.closedAt.toISOString(),
    expiresAt: doc.expiresAt.toISOString(),
    targets: doc.targets.map((target) => ({
      userId: target.userId.toHexString(),
      firstName: target.firstName,
      avatar: {
        type: target.avatar.type,
        value: target.avatar.value,
      },
    })),
  };
}

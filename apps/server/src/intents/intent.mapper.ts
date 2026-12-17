import type { Intent } from './intent.schema';
import type { IntentDto } from './intents.dto';

/**
 * Maps a stored `Intent` document to the `Intent` response DTO.
 * Never exposes `location` or `coordinates`.
 */
export function toIntentDto(intent: Intent): IntentDto {
  return {
    id: intent._id.toString(),
    groupId: intent.groupId ? intent.groupId.toString() : null,
    platform: intent.platform,
    cartValueInr: intent.cartValueInr,
    freeDeliveryGapInr: intent.freeDeliveryGapInr,
    radiusM: intent.radiusM,
    landmark: intent.landmark ?? null,
    status: intent.status,
    renewCount: intent.renewCount,
    expiresAt: intent.expiresAt.toISOString(),
    createdAt: intent.createdAt.toISOString(),
  };
}

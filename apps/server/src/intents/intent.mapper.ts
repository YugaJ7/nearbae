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
    mode: intent.mode,
    platform: intent.platform,
    itemName: intent.itemName,
    amountInr: intent.amountInr,
    cartValueInr: intent.cartValueInr ?? null,
    freeDeliveryThresholdInr: intent.freeDeliveryThresholdInr ?? null,
    deliveryFeeInr: intent.deliveryFeeInr ?? null,
    radiusM: intent.radiusM,
    landmark: intent.landmark ?? null,
    status: intent.status,
    renewCount: intent.renewCount,
    expiresAt: intent.expiresAt.toISOString(),
    createdAt: intent.createdAt.toISOString(),
  };
}

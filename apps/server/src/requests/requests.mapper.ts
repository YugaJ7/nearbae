import { type Intent } from '../intents/intent.schema';
import { type NearbyAuthor, toPublicUserDto } from '../nearby/nearby.mapper';
import { publicCancelReason, type Request } from './request.schema';
import type { RequestDto } from './requests.dto';
import { cartFigures } from './request-events.publisher';

/** Subset of receiver's `Intent` needed to compute cart impact fields on a `Request`. */
export type ReceiverIntentSummary = Pick<
  Intent,
  '_id' | 'cartValueInr' | 'freeDeliveryThresholdInr'
>;

function fallbackAuthor(userId: string): NearbyAuthor {
  return {
    _id: userId as unknown as NearbyAuthor['_id'],
    name: 'Deleted user',
    avatar: { type: 'initial', value: 'blue' },
    stats: { ratingUp: 0, ratingDown: 0, ordersPooled: 0, feesSavedInr: 0 },
  };
}

/**
 * Maps a `Request` document to OpenAPI `RequestDto`.
 * Never exposes `fromIntentId`, `toIntentId`, emails, UPI IDs, or coordinates.
 */
export function toRequestDto(
  request: Request,
  authorsById: ReadonlyMap<string, NearbyAuthor>,
  receiverIntentsById: ReadonlyMap<string, ReceiverIntentSummary>,
): RequestDto {
  const fromId = request.fromUserId.toString();
  const toId = request.toUserId.toString();
  const fromAuthor = authorsById.get(fromId) ?? fallbackAuthor(fromId);
  const toAuthor = authorsById.get(toId) ?? fallbackAuthor(toId);
  const receiverIntent = receiverIntentsById.get(request.toIntentId.toString());

  return {
    id: request._id.toString(),
    from: toPublicUserDto(fromAuthor),
    to: toPublicUserDto(toAuthor),
    fromMode: request.fromMode,
    toMode: request.toMode,
    platform: request.platform,
    amountInr: request.amountInr,
    distanceM: request.distanceM,
    ...cartFigures(request.amountInr, receiverIntent ?? null),
    groupId: request.groupId != null ? request.groupId.toString() : null,
    status: request.status,
    cancelReason: publicCancelReason(request.cancelReason),
    expiresAt: request.expiresAt.toISOString(),
    respondedAt: request.respondedAt != null ? request.respondedAt.toISOString() : null,
    createdAt: request.createdAt.toISOString(),
  };
}

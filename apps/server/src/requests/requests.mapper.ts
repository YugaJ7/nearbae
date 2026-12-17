import { type NearbyAuthor, toPublicUserDto } from '../nearby/nearby.mapper';
import { publicCancelReason, type Request } from './request.schema';
import type { RequestDto } from './requests.dto';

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
): RequestDto {
  const fromId = request.fromUserId.toString();
  const toId = request.toUserId.toString();
  const fromAuthor = authorsById.get(fromId) ?? fallbackAuthor(fromId);
  const toAuthor = authorsById.get(toId) ?? fallbackAuthor(toId);

  return {
    id: request._id.toString(),
    from: toPublicUserDto(fromAuthor),
    to: toPublicUserDto(toAuthor),
    platform: request.platform,
    fromCartValueInr: request.fromCartValueInr,
    fromGapInr: request.fromGapInr,
    distanceM: request.distanceM,
    groupId: request.groupId != null ? request.groupId.toString() : null,
    joinedImmediately: request.joinedImmediately === true,
    status: request.status,
    cancelReason: publicCancelReason(request.cancelReason),
    expiresAt: request.expiresAt.toISOString(),
    respondedAt: request.respondedAt != null ? request.respondedAt.toISOString() : null,
    createdAt: request.createdAt.toISOString(),
  };
}

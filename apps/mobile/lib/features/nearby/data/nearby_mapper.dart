import 'package:nearbae/features/intent/data/intent_mapper.dart';
import 'package:nearbae/features/nearby/domain/nearby_person.dart';
import 'package:nearbae/features/session/data/session_mapper.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

/// Maps an API [api.NearbyPerson] model to domain [NearbyPerson].
extension ApiNearbyPersonMapper on api.NearbyPerson {
  NearbyPerson toDomain() => NearbyPerson(
    intentId: intentId.value,
    userId: user.id.value,
    firstName: user.name,
    avatarColor: user.avatar.toDomainColor(),
    mode: mode.toDomain(),
    platform: platform.toDomain(),
    samePlatform: samePlatform,
    itemName: itemName,
    amountInr: amountInr.value,
    cartValueInr: cartValueInr,
    freeDeliveryGapInr: freeDeliveryGapInr,
    distanceM: distanceM,
    landmark: landmark,
    ratingUp: user.ratingUp,
    ratingDown: user.ratingDown,
    circleName: circleName,
    createdAt: postedAt,
    expiresAt: expiresAt,
  );
}

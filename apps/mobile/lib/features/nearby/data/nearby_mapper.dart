import 'package:nearbae/features/intent/data/intent_mapper.dart';
import 'package:nearbae/features/nearby/domain/nearby_person.dart';
import 'package:nearbae/features/session/data/session_mapper.dart';
import 'package:nearbae_api_client/nearbae_api_client.dart' as api;

/// Maps an API [api.NearbyPersonKind] to domain [NearbyEntryKind].
extension ApiNearbyPersonKindMapper on api.NearbyPersonKind {
  NearbyEntryKind toDomain() => switch (this) {
    api.NearbyPersonKindKnown(:final value) => switch (value) {
      api.NearbyPersonKindValue.person => NearbyEntryKind.person,
      api.NearbyPersonKindValue.group => NearbyEntryKind.group,
    },
    api.NearbyPersonKindUnknown(:final rawValue) => throw FormatException(
      'Unknown nearby kind: $rawValue',
    ),
  };
}

/// Maps an API [api.NearbyPerson] model to domain [NearbyPerson].
extension ApiNearbyPersonMapper on api.NearbyPerson {
  NearbyPerson toDomain() => NearbyPerson(
    kind: kind.toDomain(),
    intentId: intentId.value,
    userId: user?.id.value,
    firstName: user?.name ?? '',
    avatarColor: user?.avatar.toDomainColor(),
    platform: platform.toDomain(),
    cartValueInr: cartValueInr,
    freeDeliveryGapInr: freeDeliveryGapInr,
    closesMyGap: closesMyGap,
    distanceM: distanceM,
    landmark: landmark,
    ratingUp: user?.ratingUp ?? 0,
    ratingDown: user?.ratingDown ?? 0,
    circleName: circleName,
    groupId: groupId?.value,
    memberCount: memberCount,
    memberFirstNames: memberFirstNames,
    hasHost: hasHost,
    createdAt: postedAt,
    expiresAt: expiresAt,
  );
}

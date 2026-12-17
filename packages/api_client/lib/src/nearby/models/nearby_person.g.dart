// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nearby_person.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NearbyPerson _$NearbyPersonFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'kind',
      'intentId',
      'platform',
      'cartValueInr',
      'freeDeliveryGapInr',
      'closesMyGap',
      'distanceM',
      'user',
      'landmark',
      'circleName',
      'groupId',
      'memberCount',
      'memberFirstNames',
      'hasHost',
      'postedAt',
      'expiresAt',
    ],
    disallowNullValues: const [
      'kind',
      'platform',
      'cartValueInr',
      'freeDeliveryGapInr',
      'closesMyGap',
      'distanceM',
      'memberFirstNames',
      'hasHost',
      'postedAt',
      'expiresAt',
    ],
  );
  return NearbyPerson(
    kind: NearbyPerson._read_kind(json['kind']),
    intentId: NearbyPerson._read_intentId(json['intentId']),
    platform: NearbyPerson._read_platform(json['platform']),
    cartValueInr: NearbyPerson._read_cartValueInr(json['cartValueInr']),
    freeDeliveryGapInr: NearbyPerson._read_freeDeliveryGapInr(
      json['freeDeliveryGapInr'],
    ),
    closesMyGap: json['closesMyGap'] as bool,
    distanceM: NearbyPerson._read_distanceM(json['distanceM']),
    user: json['user'] == null
        ? null
        : PublicUser.fromJson(json['user'] as Map<String, dynamic>),
    landmark: json['landmark'] as String?,
    circleName: json['circleName'] as String?,
    groupId: NearbyPerson._read_groupId(json['groupId']),
    memberCount: NearbyPerson._read_memberCount(json['memberCount']),
    memberFirstNames: (json['memberFirstNames'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    hasHost: json['hasHost'] as bool,
    postedAt: NearbyPerson._read_postedAt(json['postedAt']),
    expiresAt: NearbyPerson._read_expiresAt(json['expiresAt']),
    additionalProperties:
        NearbyPerson._extras(json, 'additionalProperties') == null
        ? const {}
        : NearbyPerson._readExtras(
            NearbyPerson._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$NearbyPersonToJson(NearbyPerson instance) =>
    <String, dynamic>{
      'kind': ?NearbyPerson._write_kind(instance.kind),
      'intentId': NearbyPerson._write_intentId(instance.intentId),
      'platform': ?NearbyPerson._write_platform(instance.platform),
      'cartValueInr': ?NearbyPerson._write_cartValueInr(instance.cartValueInr),
      'freeDeliveryGapInr': ?NearbyPerson._write_freeDeliveryGapInr(
        instance.freeDeliveryGapInr,
      ),
      'closesMyGap': instance.closesMyGap,
      'distanceM': ?NearbyPerson._write_distanceM(instance.distanceM),
      'user': instance.user?.toJson(),
      'landmark': instance.landmark,
      'circleName': instance.circleName,
      'groupId': NearbyPerson._write_groupId(instance.groupId),
      'memberCount': NearbyPerson._write_memberCount(instance.memberCount),
      'memberFirstNames': instance.memberFirstNames,
      'hasHost': instance.hasHost,
      'postedAt': ?NearbyPerson._write_postedAt(instance.postedAt),
      'expiresAt': ?NearbyPerson._write_expiresAt(instance.expiresAt),
    };

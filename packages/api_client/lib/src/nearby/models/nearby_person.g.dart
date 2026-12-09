// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nearby_person.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NearbyPerson _$NearbyPersonFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'intentId',
      'user',
      'mode',
      'platform',
      'samePlatform',
      'itemName',
      'amountInr',
      'cartValueInr',
      'freeDeliveryGapInr',
      'distanceM',
      'landmark',
      'circleName',
      'circleOnly',
      'womenOnly',
      'postedAt',
      'expiresAt',
    ],
    disallowNullValues: const [
      'user',
      'mode',
      'platform',
      'samePlatform',
      'itemName',
      'distanceM',
      'circleOnly',
      'womenOnly',
      'postedAt',
      'expiresAt',
    ],
  );
  return NearbyPerson(
    intentId: NearbyPerson._read_intentId(json['intentId']),
    user: PublicUser.fromJson(json['user'] as Map<String, dynamic>),
    mode: NearbyPerson._read_mode(json['mode']),
    platform: NearbyPerson._read_platform(json['platform']),
    samePlatform: json['samePlatform'] as bool,
    itemName: json['itemName'] as String,
    amountInr: NearbyPerson._read_amountInr(json['amountInr']),
    cartValueInr: NearbyPerson._read_cartValueInr(json['cartValueInr']),
    freeDeliveryGapInr: NearbyPerson._read_freeDeliveryGapInr(
      json['freeDeliveryGapInr'],
    ),
    distanceM: NearbyPerson._read_distanceM(json['distanceM']),
    landmark: json['landmark'] as String?,
    circleName: json['circleName'] as String?,
    circleOnly: json['circleOnly'] as bool,
    womenOnly: json['womenOnly'] as bool,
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
      'intentId': NearbyPerson._write_intentId(instance.intentId),
      'user': instance.user.toJson(),
      'mode': ?NearbyPerson._write_mode(instance.mode),
      'platform': ?NearbyPerson._write_platform(instance.platform),
      'samePlatform': instance.samePlatform,
      'itemName': instance.itemName,
      'amountInr': NearbyPerson._write_amountInr(instance.amountInr),
      'cartValueInr': NearbyPerson._write_cartValueInr(instance.cartValueInr),
      'freeDeliveryGapInr': NearbyPerson._write_freeDeliveryGapInr(
        instance.freeDeliveryGapInr,
      ),
      'distanceM': ?NearbyPerson._write_distanceM(instance.distanceM),
      'landmark': instance.landmark,
      'circleName': instance.circleName,
      'circleOnly': instance.circleOnly,
      'womenOnly': instance.womenOnly,
      'postedAt': ?NearbyPerson._write_postedAt(instance.postedAt),
      'expiresAt': ?NearbyPerson._write_expiresAt(instance.expiresAt),
    };

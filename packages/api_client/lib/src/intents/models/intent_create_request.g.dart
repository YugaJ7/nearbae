// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'intent_create_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IntentCreateRequest _$IntentCreateRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'platform',
      'cartValueInr',
      'freeDeliveryGapInr',
      'radiusM',
      'location',
      'landmark',
    ],
    requiredKeys: const [
      'platform',
      'cartValueInr',
      'freeDeliveryGapInr',
      'radiusM',
      'location',
    ],
    disallowNullValues: const [
      'platform',
      'cartValueInr',
      'freeDeliveryGapInr',
      'radiusM',
      'location',
      'landmark',
    ],
  );
  return IntentCreateRequest(
    platform: IntentCreateRequest._read_platform(json['platform']),
    cartValueInr: IntentCreateRequest._read_cartValueInr(json['cartValueInr']),
    freeDeliveryGapInr: IntentCreateRequest._read_freeDeliveryGapInr(
      json['freeDeliveryGapInr'],
    ),
    radiusM: IntentCreateRequest._read_radiusM(json['radiusM']),
    location: GeoPointInput.fromJson(json['location'] as Map<String, dynamic>),
    landmark: json['landmark'] as String?,
  );
}

Map<String, dynamic> _$IntentCreateRequestToJson(
  IntentCreateRequest instance,
) => <String, dynamic>{
  'platform': ?IntentCreateRequest._write_platform(instance.platform),
  'cartValueInr': ?IntentCreateRequest._write_cartValueInr(
    instance.cartValueInr,
  ),
  'freeDeliveryGapInr': ?IntentCreateRequest._write_freeDeliveryGapInr(
    instance.freeDeliveryGapInr,
  ),
  'radiusM': ?IntentCreateRequest._write_radiusM(instance.radiusM),
  'location': instance.location.toJson(),
  'landmark': ?instance.landmark,
};

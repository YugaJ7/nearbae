// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'intent_update_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IntentUpdateRequest _$IntentUpdateRequestFromJson(Map<String, dynamic> json) {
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
    disallowNullValues: const [
      'platform',
      'cartValueInr',
      'freeDeliveryGapInr',
      'radiusM',
      'location',
      'landmark',
    ],
  );
  return IntentUpdateRequest(
    platform: IntentUpdateRequest._read_platform(json['platform']),
    cartValueInr: IntentUpdateRequest._read_cartValueInr(json['cartValueInr']),
    freeDeliveryGapInr: IntentUpdateRequest._read_freeDeliveryGapInr(
      json['freeDeliveryGapInr'],
    ),
    radiusM: IntentUpdateRequest._read_radiusM(json['radiusM']),
    location: json['location'] == null
        ? null
        : GeoPointInput.fromJson(json['location'] as Map<String, dynamic>),
    landmark: json['landmark'] as String?,
  );
}

Map<String, dynamic> _$IntentUpdateRequestToJson(
  IntentUpdateRequest instance,
) => <String, dynamic>{
  'platform': ?IntentUpdateRequest._write_platform(instance.platform),
  'cartValueInr': ?IntentUpdateRequest._write_cartValueInr(
    instance.cartValueInr,
  ),
  'freeDeliveryGapInr': ?IntentUpdateRequest._write_freeDeliveryGapInr(
    instance.freeDeliveryGapInr,
  ),
  'radiusM': ?IntentUpdateRequest._write_radiusM(instance.radiusM),
  'location': ?instance.location?.toJson(),
  'landmark': ?instance.landmark,
};

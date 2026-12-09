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
      'itemName',
      'amountInr',
      'cartValueInr',
      'freeDeliveryThresholdInr',
      'deliveryFeeInr',
      'radiusM',
      'location',
      'landmark',
      'circleOnly',
      'womenOnly',
    ],
    disallowNullValues: const [
      'platform',
      'itemName',
      'amountInr',
      'cartValueInr',
      'radiusM',
      'location',
      'landmark',
      'circleOnly',
      'womenOnly',
    ],
  );
  return IntentUpdateRequest(
    platform: IntentUpdateRequest._read_platform(json['platform']),
    itemName: json['itemName'] as String?,
    amountInr: IntentUpdateRequest._read_amountInr(json['amountInr']),
    cartValueInr: IntentUpdateRequest._read_cartValueInr(json['cartValueInr']),
    freeDeliveryThresholdInr:
        IntentUpdateRequest._read_freeDeliveryThresholdInr(
          json['freeDeliveryThresholdInr'],
        ),
    deliveryFeeInr: IntentUpdateRequest._read_deliveryFeeInr(
      json['deliveryFeeInr'],
    ),
    radiusM: IntentUpdateRequest._read_radiusM(json['radiusM']),
    location: json['location'] == null
        ? null
        : GeoPointInput.fromJson(json['location'] as Map<String, dynamic>),
    landmark: json['landmark'] as String?,
    circleOnly: json['circleOnly'] as bool?,
    womenOnly: json['womenOnly'] as bool?,
  );
}

Map<String, dynamic> _$IntentUpdateRequestToJson(
  IntentUpdateRequest instance,
) => <String, dynamic>{
  'platform': ?IntentUpdateRequest._write_platform(instance.platform),
  'itemName': ?instance.itemName,
  'amountInr': ?IntentUpdateRequest._write_amountInr(instance.amountInr),
  'cartValueInr': ?IntentUpdateRequest._write_cartValueInr(
    instance.cartValueInr,
  ),
  'freeDeliveryThresholdInr':
      ?IntentUpdateRequest._write_freeDeliveryThresholdInr(
        instance.freeDeliveryThresholdInr,
      ),
  'deliveryFeeInr': ?IntentUpdateRequest._write_deliveryFeeInr(
    instance.deliveryFeeInr,
  ),
  'radiusM': ?IntentUpdateRequest._write_radiusM(instance.radiusM),
  'location': ?instance.location?.toJson(),
  'landmark': ?instance.landmark,
  'circleOnly': ?instance.circleOnly,
  'womenOnly': ?instance.womenOnly,
};

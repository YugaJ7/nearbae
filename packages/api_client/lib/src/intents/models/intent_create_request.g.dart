// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'intent_create_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IntentCreateRequest _$IntentCreateRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'mode',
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
    requiredKeys: const [
      'mode',
      'platform',
      'itemName',
      'amountInr',
      'radiusM',
      'location',
      'circleOnly',
      'womenOnly',
    ],
    disallowNullValues: const [
      'mode',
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
  );
  return IntentCreateRequest(
    mode: IntentCreateRequest._read_mode(json['mode']),
    platform: IntentCreateRequest._read_platform(json['platform']),
    itemName: json['itemName'] as String,
    amountInr: IntentCreateRequest._read_amountInr(json['amountInr']),
    cartValueInr: IntentCreateRequest._read_cartValueInr(json['cartValueInr']),
    freeDeliveryThresholdInr:
        IntentCreateRequest._read_freeDeliveryThresholdInr(
          json['freeDeliveryThresholdInr'],
        ),
    deliveryFeeInr: IntentCreateRequest._read_deliveryFeeInr(
      json['deliveryFeeInr'],
    ),
    radiusM: IntentCreateRequest._read_radiusM(json['radiusM']),
    location: GeoPointInput.fromJson(json['location'] as Map<String, dynamic>),
    landmark: json['landmark'] as String?,
    circleOnly: json['circleOnly'] as bool,
    womenOnly: json['womenOnly'] as bool,
  );
}

Map<String, dynamic> _$IntentCreateRequestToJson(
  IntentCreateRequest instance,
) => <String, dynamic>{
  'mode': ?IntentCreateRequest._write_mode(instance.mode),
  'platform': ?IntentCreateRequest._write_platform(instance.platform),
  'itemName': instance.itemName,
  'amountInr': ?IntentCreateRequest._write_amountInr(instance.amountInr),
  'cartValueInr': ?IntentCreateRequest._write_cartValueInr(
    instance.cartValueInr,
  ),
  'freeDeliveryThresholdInr':
      ?IntentCreateRequest._write_freeDeliveryThresholdInr(
        instance.freeDeliveryThresholdInr,
      ),
  'deliveryFeeInr': ?IntentCreateRequest._write_deliveryFeeInr(
    instance.deliveryFeeInr,
  ),
  'radiusM': ?IntentCreateRequest._write_radiusM(instance.radiusM),
  'location': instance.location.toJson(),
  'landmark': ?instance.landmark,
  'circleOnly': instance.circleOnly,
  'womenOnly': instance.womenOnly,
};

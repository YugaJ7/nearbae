// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'intent.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Intent _$IntentFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'mode',
      'platform',
      'itemName',
      'amountInr',
      'radiusM',
      'circleOnly',
      'womenOnly',
      'status',
      'renewCount',
      'expiresAt',
      'createdAt',
    ],
    disallowNullValues: const [
      'mode',
      'platform',
      'itemName',
      'radiusM',
      'circleOnly',
      'womenOnly',
      'status',
      'renewCount',
      'expiresAt',
      'createdAt',
    ],
  );
  return Intent(
    id: Intent._read_id(json['id']),
    groupId: !json.containsKey('groupId')
        ? null
        : Intent._read_groupId(json['groupId']),
    mode: Intent._read_mode(json['mode']),
    platform: Intent._read_platform(json['platform']),
    itemName: json['itemName'] as String,
    amountInr: Intent._read_amountInr(json['amountInr']),
    cartValueInr: Intent._read_cartValueInr(json['cartValueInr']),
    freeDeliveryThresholdInr: Intent._read_freeDeliveryThresholdInr(
      json['freeDeliveryThresholdInr'],
    ),
    deliveryFeeInr: Intent._read_deliveryFeeInr(json['deliveryFeeInr']),
    radiusM: Intent._read_radiusM(json['radiusM']),
    landmark: json['landmark'] as String?,
    circleOnly: json['circleOnly'] as bool,
    womenOnly: json['womenOnly'] as bool,
    status: Intent._read_status(json['status']),
    renewCount: Intent._read_renewCount(json['renewCount']),
    expiresAt: Intent._read_expiresAt(json['expiresAt']),
    createdAt: Intent._read_createdAt(json['createdAt']),
    additionalProperties: Intent._extras(json, 'additionalProperties') == null
        ? const {}
        : Intent._readExtras(Intent._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$IntentToJson(Intent instance) => <String, dynamic>{
  'id': Intent._write_id(instance.id),
  if (instance.groupId case final $value?)
    'groupId': Intent._write_groupId($value),
  'mode': ?Intent._write_mode(instance.mode),
  'platform': ?Intent._write_platform(instance.platform),
  'itemName': instance.itemName,
  'amountInr': Intent._write_amountInr(instance.amountInr),
  'cartValueInr': ?Intent._write_cartValueInr(instance.cartValueInr),
  'freeDeliveryThresholdInr': ?Intent._write_freeDeliveryThresholdInr(
    instance.freeDeliveryThresholdInr,
  ),
  'deliveryFeeInr': ?Intent._write_deliveryFeeInr(instance.deliveryFeeInr),
  'radiusM': ?Intent._write_radiusM(instance.radiusM),
  'landmark': ?instance.landmark,
  'circleOnly': instance.circleOnly,
  'womenOnly': instance.womenOnly,
  'status': ?Intent._write_status(instance.status),
  'renewCount': ?Intent._write_renewCount(instance.renewCount),
  'expiresAt': ?Intent._write_expiresAt(instance.expiresAt),
  'createdAt': ?Intent._write_createdAt(instance.createdAt),
};

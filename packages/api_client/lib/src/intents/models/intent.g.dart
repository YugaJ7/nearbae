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
      'groupId',
      'platform',
      'cartValueInr',
      'freeDeliveryGapInr',
      'radiusM',
      'status',
      'renewCount',
      'expiresAt',
      'createdAt',
    ],
    disallowNullValues: const [
      'platform',
      'cartValueInr',
      'freeDeliveryGapInr',
      'radiusM',
      'status',
      'renewCount',
      'expiresAt',
      'createdAt',
    ],
  );
  return Intent(
    id: Intent._read_id(json['id']),
    groupId: Intent._read_groupId(json['groupId']),
    platform: Intent._read_platform(json['platform']),
    cartValueInr: Intent._read_cartValueInr(json['cartValueInr']),
    freeDeliveryGapInr: Intent._read_freeDeliveryGapInr(
      json['freeDeliveryGapInr'],
    ),
    radiusM: Intent._read_radiusM(json['radiusM']),
    landmark: json['landmark'] as String?,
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
  'groupId': Intent._write_groupId(instance.groupId),
  'platform': ?Intent._write_platform(instance.platform),
  'cartValueInr': ?Intent._write_cartValueInr(instance.cartValueInr),
  'freeDeliveryGapInr': ?Intent._write_freeDeliveryGapInr(
    instance.freeDeliveryGapInr,
  ),
  'radiusM': ?Intent._write_radiusM(instance.radiusM),
  'landmark': ?instance.landmark,
  'status': ?Intent._write_status(instance.status),
  'renewCount': ?Intent._write_renewCount(instance.renewCount),
  'expiresAt': ?Intent._write_expiresAt(instance.expiresAt),
  'createdAt': ?Intent._write_createdAt(instance.createdAt),
};

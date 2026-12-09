// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'circle.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Circle _$CircleFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'name',
      'type',
      'city',
      'womenOnly',
      'memberCount',
      'isMember',
    ],
    disallowNullValues: const [
      'name',
      'type',
      'city',
      'womenOnly',
      'memberCount',
      'joinByEmail',
      'isMember',
    ],
  );
  return Circle(
    id: Circle._read_id(json['id']),
    name: json['name'] as String,
    type: Circle._read_type(json['type']),
    city: json['city'] as String,
    landmark: json['landmark'] as String?,
    womenOnly: json['womenOnly'] as bool,
    memberCount: Circle._read_memberCount(json['memberCount']),
    approxDistanceM: Circle._read_approxDistanceM(json['approxDistanceM']),
    joinByEmail: json['joinByEmail'] as bool?,
    isMember: json['isMember'] as bool,
    additionalProperties: Circle._extras(json, 'additionalProperties') == null
        ? const {}
        : Circle._readExtras(Circle._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$CircleToJson(Circle instance) => <String, dynamic>{
  'id': Circle._write_id(instance.id),
  'name': instance.name,
  'type': ?Circle._write_type(instance.type),
  'city': instance.city,
  'landmark': ?instance.landmark,
  'womenOnly': instance.womenOnly,
  'memberCount': ?Circle._write_memberCount(instance.memberCount),
  'approxDistanceM': ?Circle._write_approxDistanceM(instance.approxDistanceM),
  'joinByEmail': ?instance.joinByEmail,
  'isMember': instance.isMember,
};

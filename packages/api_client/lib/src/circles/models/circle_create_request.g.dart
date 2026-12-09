// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'circle_create_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CircleCreateRequest _$CircleCreateRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'name',
      'type',
      'city',
      'location',
      'landmark',
      'womenOnly',
    ],
    requiredKeys: const ['name', 'type', 'city', 'location', 'womenOnly'],
    disallowNullValues: const [
      'name',
      'type',
      'city',
      'location',
      'landmark',
      'womenOnly',
    ],
  );
  return CircleCreateRequest(
    name: json['name'] as String,
    type: CircleCreateRequest._read_type(json['type']),
    city: json['city'] as String,
    location: GeoPointInput.fromJson(json['location'] as Map<String, dynamic>),
    landmark: json['landmark'] as String?,
    womenOnly: json['womenOnly'] as bool,
  );
}

Map<String, dynamic> _$CircleCreateRequestToJson(
  CircleCreateRequest instance,
) => <String, dynamic>{
  'name': instance.name,
  'type': ?CircleCreateRequest._write_type(instance.type),
  'city': instance.city,
  'location': instance.location.toJson(),
  'landmark': ?instance.landmark,
  'womenOnly': instance.womenOnly,
};

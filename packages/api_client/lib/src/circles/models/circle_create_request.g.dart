// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'circle_create_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CircleCreateRequest _$CircleCreateRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['name', 'type', 'city', 'location', 'landmark'],
    requiredKeys: const ['name', 'type', 'city', 'location'],
    disallowNullValues: const ['name', 'type', 'city', 'location', 'landmark'],
  );
  return CircleCreateRequest(
    name: json['name'] as String,
    type: CircleCreateRequest._read_type(json['type']),
    city: json['city'] as String,
    location: GeoPointInput.fromJson(json['location'] as Map<String, dynamic>),
    landmark: json['landmark'] as String?,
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
};

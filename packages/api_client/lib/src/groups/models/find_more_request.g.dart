// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'find_more_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FindMoreRequest _$FindMoreRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['location', 'landmark'],
    requiredKeys: const ['location'],
    disallowNullValues: const ['location', 'landmark'],
  );
  return FindMoreRequest(
    location: GeoPointInput.fromJson(json['location'] as Map<String, dynamic>),
    landmark: json['landmark'] as String?,
  );
}

Map<String, dynamic> _$FindMoreRequestToJson(FindMoreRequest instance) =>
    <String, dynamic>{
      'location': instance.location.toJson(),
      'landmark': ?instance.landmark,
    };

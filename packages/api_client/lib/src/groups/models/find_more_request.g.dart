// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'find_more_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

FindMoreRequest _$FindMoreRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['location', 'radiusM', 'landmark'],
    requiredKeys: const ['location'],
    disallowNullValues: const ['location', 'radiusM', 'landmark'],
  );
  return FindMoreRequest(
    location: GeoPointInput.fromJson(json['location'] as Map<String, dynamic>),
    radiusM: FindMoreRequest._read_radiusM(json['radiusM']),
    landmark: json['landmark'] as String?,
  );
}

Map<String, dynamic> _$FindMoreRequestToJson(FindMoreRequest instance) =>
    <String, dynamic>{
      'location': instance.location.toJson(),
      'radiusM': ?FindMoreRequest._write_radiusM(instance.radiusM),
      'landmark': ?instance.landmark,
    };

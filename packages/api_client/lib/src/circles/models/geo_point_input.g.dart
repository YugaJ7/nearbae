// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'geo_point_input.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GeoPointInput _$GeoPointInputFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['lat', 'lng'],
    disallowNullValues: const ['lat', 'lng'],
  );
  return GeoPointInput(
    lat: json['lat'] as num,
    lng: json['lng'] as num,
    additionalProperties:
        GeoPointInput._extras(json, 'additionalProperties') == null
        ? const {}
        : GeoPointInput._readExtras(
            GeoPointInput._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$GeoPointInputToJson(GeoPointInput instance) =>
    <String, dynamic>{'lat': instance.lat, 'lng': instance.lng};

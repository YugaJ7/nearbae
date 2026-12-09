// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dev_seed_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DevSeedRequest _$DevSeedRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'lat',
      'lng',
      'count',
      'radiusM',
      'platforms',
      'autoRespond',
    ],
    requiredKeys: const ['lat', 'lng', 'count'],
    disallowNullValues: const [
      'lat',
      'lng',
      'count',
      'radiusM',
      'platforms',
      'autoRespond',
    ],
  );
  return DevSeedRequest(
    lat: json['lat'] as num,
    lng: json['lng'] as num,
    count: DevSeedRequest._read_count(json['count']),
    radiusM: DevSeedRequest._read_radiusM(json['radiusM']),
    platforms: DevSeedRequest._read_platforms(json['platforms']),
    autoRespond: json['autoRespond'] == null
        ? null
        : DevSeedRequestAutoRespond.fromJson(
            json['autoRespond'] as Map<String, dynamic>,
          ),
  );
}

Map<String, dynamic> _$DevSeedRequestToJson(DevSeedRequest instance) =>
    <String, dynamic>{
      'lat': instance.lat,
      'lng': instance.lng,
      'count': ?DevSeedRequest._write_count(instance.count),
      'radiusM': ?DevSeedRequest._write_radiusM(instance.radiusM),
      'platforms': ?DevSeedRequest._write_platforms(instance.platforms),
      'autoRespond': ?instance.autoRespond?.toJson(),
    };

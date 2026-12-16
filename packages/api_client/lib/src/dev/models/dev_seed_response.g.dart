// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dev_seed_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DevSeedResponse _$DevSeedResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['userIds', 'intentIds'],
    disallowNullValues: const ['userIds', 'intentIds'],
  );
  return DevSeedResponse(
    userIds: DevSeedResponse._read_userIds(json['userIds']),
    intentIds: DevSeedResponse._read_intentIds(json['intentIds']),
    additionalProperties:
        DevSeedResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : DevSeedResponse._readExtras(
            DevSeedResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$DevSeedResponseToJson(DevSeedResponse instance) =>
    <String, dynamic>{
      'userIds': ?DevSeedResponse._write_userIds(instance.userIds),
      'intentIds': ?DevSeedResponse._write_intentIds(instance.intentIds),
    };

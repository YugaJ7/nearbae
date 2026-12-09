// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'avatar.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Avatar _$AvatarFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['type', 'value'],
    disallowNullValues: const ['type', 'value'],
  );
  return Avatar(
    type: Avatar._read_type(json['type']),
    value: json['value'] as String,
    additionalProperties: Avatar._extras(json, 'additionalProperties') == null
        ? const {}
        : Avatar._readExtras(Avatar._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$AvatarToJson(Avatar instance) => <String, dynamic>{
  'type': ?Avatar._write_type(instance.type),
  'value': instance.value,
};

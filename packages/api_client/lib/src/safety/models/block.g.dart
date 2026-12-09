// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'block.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Block _$BlockFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['user', 'createdAt'],
    disallowNullValues: const ['user', 'createdAt'],
  );
  return Block(
    user: PublicUser.fromJson(json['user'] as Map<String, dynamic>),
    createdAt: Block._read_createdAt(json['createdAt']),
    additionalProperties: Block._extras(json, 'additionalProperties') == null
        ? const {}
        : Block._readExtras(Block._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$BlockToJson(Block instance) => <String, dynamic>{
  'user': instance.user.toJson(),
  'createdAt': ?Block._write_createdAt(instance.createdAt),
};

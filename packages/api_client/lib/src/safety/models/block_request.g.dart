// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'block_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BlockRequest _$BlockRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['userId'],
    requiredKeys: const ['userId'],
  );
  return BlockRequest(userId: BlockRequest._read_userId(json['userId']));
}

Map<String, dynamic> _$BlockRequestToJson(BlockRequest instance) =>
    <String, dynamic>{'userId': BlockRequest._write_userId(instance.userId)};

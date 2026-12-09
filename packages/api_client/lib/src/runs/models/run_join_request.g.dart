// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'run_join_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RunJoinRequest _$RunJoinRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['item', 'shareInr'],
    requiredKeys: const ['item', 'shareInr'],
    disallowNullValues: const ['item', 'shareInr'],
  );
  return RunJoinRequest(
    item: ItemSnapshot.fromJson(json['item'] as Map<String, dynamic>),
    shareInr: RunJoinRequest._read_shareInr(json['shareInr']),
  );
}

Map<String, dynamic> _$RunJoinRequestToJson(RunJoinRequest instance) =>
    <String, dynamic>{
      'item': instance.item.toJson(),
      'shareInr': ?RunJoinRequest._write_shareInr(instance.shareInr),
    };

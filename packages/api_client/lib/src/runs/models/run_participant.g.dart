// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'run_participant.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RunParticipant _$RunParticipantFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['user', 'shareInr', 'joinedAt'],
    disallowNullValues: const ['user', 'joinedAt'],
  );
  return RunParticipant(
    user: PublicUser.fromJson(json['user'] as Map<String, dynamic>),
    item: json['item'] == null
        ? null
        : ItemSnapshot.fromJson(json['item'] as Map<String, dynamic>),
    shareInr: RunParticipant._read_shareInr(json['shareInr']),
    joinedAt: RunParticipant._read_joinedAt(json['joinedAt']),
    additionalProperties:
        RunParticipant._extras(json, 'additionalProperties') == null
        ? const {}
        : RunParticipant._readExtras(
            RunParticipant._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RunParticipantToJson(RunParticipant instance) =>
    <String, dynamic>{
      'user': instance.user.toJson(),
      'item': ?instance.item?.toJson(),
      'shareInr': RunParticipant._write_shareInr(instance.shareInr),
      'joinedAt': ?RunParticipant._write_joinedAt(instance.joinedAt),
    };

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'run.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Run _$RunFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'circle',
      'host',
      'platform',
      'title',
      'scheduledAt',
      'maxPeople',
      'participants',
      'status',
      'joined',
    ],
    disallowNullValues: const [
      'circle',
      'host',
      'platform',
      'title',
      'scheduledAt',
      'maxPeople',
      'participants',
      'status',
      'joined',
    ],
  );
  return Run(
    id: Run._read_id(json['id']),
    circle: RunCircle.fromJson(json['circle'] as Map<String, dynamic>),
    host: PublicUser.fromJson(json['host'] as Map<String, dynamic>),
    platform: Run._read_platform(json['platform']),
    title: json['title'] as String,
    scheduledAt: Run._read_scheduledAt(json['scheduledAt']),
    maxPeople: Run._read_maxPeople(json['maxPeople']),
    participants: (json['participants'] as List<dynamic>)
        .map((e) => RunParticipant.fromJson(e as Map<String, dynamic>))
        .toList(),
    status: Run._read_status(json['status']),
    cancelReason: Run._read_cancelReason(json['cancelReason']),
    groupId: !json.containsKey('groupId')
        ? null
        : Run._read_groupId(json['groupId']),
    joined: json['joined'] as bool,
    additionalProperties: Run._extras(json, 'additionalProperties') == null
        ? const {}
        : Run._readExtras(Run._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$RunToJson(Run instance) => <String, dynamic>{
  'id': Run._write_id(instance.id),
  'circle': instance.circle.toJson(),
  'host': instance.host.toJson(),
  'platform': ?Run._write_platform(instance.platform),
  'title': instance.title,
  'scheduledAt': ?Run._write_scheduledAt(instance.scheduledAt),
  'maxPeople': ?Run._write_maxPeople(instance.maxPeople),
  'participants': instance.participants.map((e) => e.toJson()).toList(),
  'status': ?Run._write_status(instance.status),
  'cancelReason': ?Run._write_cancelReason(instance.cancelReason),
  if (instance.groupId case final $value?)
    'groupId': Run._write_groupId($value),
  'joined': instance.joined,
};

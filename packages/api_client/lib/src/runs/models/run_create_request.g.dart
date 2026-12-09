// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'run_create_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RunCreateRequest _$RunCreateRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'circleId',
      'platform',
      'title',
      'scheduledAt',
      'hostItem',
    ],
    requiredKeys: const ['circleId', 'platform', 'title', 'scheduledAt'],
    disallowNullValues: const ['platform', 'title', 'scheduledAt', 'hostItem'],
  );
  return RunCreateRequest(
    circleId: RunCreateRequest._read_circleId(json['circleId']),
    platform: RunCreateRequest._read_platform(json['platform']),
    title: json['title'] as String,
    scheduledAt: RunCreateRequest._read_scheduledAt(json['scheduledAt']),
    hostItem: json['hostItem'] == null
        ? null
        : ItemSnapshot.fromJson(json['hostItem'] as Map<String, dynamic>),
  );
}

Map<String, dynamic> _$RunCreateRequestToJson(RunCreateRequest instance) =>
    <String, dynamic>{
      'circleId': RunCreateRequest._write_circleId(instance.circleId),
      'platform': ?RunCreateRequest._write_platform(instance.platform),
      'title': instance.title,
      'scheduledAt': ?RunCreateRequest._write_scheduledAt(instance.scheduledAt),
      'hostItem': ?instance.hostItem?.toJson(),
    };

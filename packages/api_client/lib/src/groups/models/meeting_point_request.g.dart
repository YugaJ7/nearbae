// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meeting_point_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeetingPointRequest _$MeetingPointRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['label', 'note'],
    requiredKeys: const ['label'],
    disallowNullValues: const ['label', 'note'],
  );
  return MeetingPointRequest(
    label: json['label'] as String,
    note: json['note'] as String?,
  );
}

Map<String, dynamic> _$MeetingPointRequestToJson(
  MeetingPointRequest instance,
) => <String, dynamic>{'label': instance.label, 'note': ?instance.note};

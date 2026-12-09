// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rt_run_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RtRunSummary _$RtRunSummaryFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'circleId',
      'circleName',
      'title',
      'platform',
      'scheduledAt',
      'hostId',
      'hostName',
      'participantCount',
      'maxPeople',
      'joined',
      'status',
      'cancelReason',
      'groupId',
    ],
    disallowNullValues: const [
      'circleName',
      'title',
      'platform',
      'scheduledAt',
      'hostName',
      'participantCount',
      'maxPeople',
      'joined',
      'status',
    ],
  );
  return RtRunSummary(
    id: RtRunSummary._read_id(json['id']),
    circleId: RtRunSummary._read_circleId(json['circleId']),
    circleName: json['circleName'] as String,
    title: json['title'] as String,
    platform: RtRunSummary._read_platform(json['platform']),
    scheduledAt: RtRunSummary._read_scheduledAt(json['scheduledAt']),
    hostId: RtRunSummary._read_hostId(json['hostId']),
    hostName: json['hostName'] as String,
    participantCount: RtRunSummary._read_participantCount(
      json['participantCount'],
    ),
    maxPeople: RtRunSummary._read_maxPeople(json['maxPeople']),
    joined: json['joined'] as bool,
    status: RtRunSummary._read_status(json['status']),
    cancelReason: RtRunSummary._read_cancelReason(json['cancelReason']),
    groupId: RtRunSummary._read_groupId(json['groupId']),
    additionalProperties:
        RtRunSummary._extras(json, 'additionalProperties') == null
        ? const {}
        : RtRunSummary._readExtras(
            RtRunSummary._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RtRunSummaryToJson(RtRunSummary instance) =>
    <String, dynamic>{
      'id': RtRunSummary._write_id(instance.id),
      'circleId': RtRunSummary._write_circleId(instance.circleId),
      'circleName': instance.circleName,
      'title': instance.title,
      'platform': ?RtRunSummary._write_platform(instance.platform),
      'scheduledAt': ?RtRunSummary._write_scheduledAt(instance.scheduledAt),
      'hostId': RtRunSummary._write_hostId(instance.hostId),
      'hostName': instance.hostName,
      'participantCount': ?RtRunSummary._write_participantCount(
        instance.participantCount,
      ),
      'maxPeople': ?RtRunSummary._write_maxPeople(instance.maxPeople),
      'joined': instance.joined,
      'status': ?RtRunSummary._write_status(instance.status),
      'cancelReason': RtRunSummary._write_cancelReason(instance.cancelReason),
      'groupId': RtRunSummary._write_groupId(instance.groupId),
    };

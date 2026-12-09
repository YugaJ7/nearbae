// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportRequest _$ReportRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const [
      'targetUserId',
      'groupId',
      'reason',
      'details',
      'alsoBlock',
    ],
    requiredKeys: const ['targetUserId', 'reason'],
    disallowNullValues: const ['reason', 'details', 'alsoBlock'],
  );
  return ReportRequest(
    targetUserId: ReportRequest._read_targetUserId(json['targetUserId']),
    groupId: !json.containsKey('groupId')
        ? null
        : ReportRequest._read_groupId(json['groupId']),
    reason: ReportRequest._read_reason(json['reason']),
    details: json['details'] as String?,
    alsoBlock: ReportRequest._presentValue(json, 'alsoBlock') == null
        ? false
        : ReportRequest._read_alsoBlock(
            ReportRequest._presentValue(json, 'alsoBlock') as Object,
          ),
  );
}

Map<String, dynamic> _$ReportRequestToJson(ReportRequest instance) =>
    <String, dynamic>{
      'targetUserId': ReportRequest._write_targetUserId(instance.targetUserId),
      if (instance.groupId case final $value?)
        'groupId': ReportRequest._write_groupId($value),
      'reason': ?ReportRequest._write_reason(instance.reason),
      'details': ?instance.details,
      'alsoBlock': ?ReportRequest._write_alsoBlock(instance.alsoBlock),
    };

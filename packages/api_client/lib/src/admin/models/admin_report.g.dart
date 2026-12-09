// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_report.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminReport _$AdminReportFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'reporterId',
      'targetUserId',
      'reason',
      'status',
      'createdAt',
    ],
    disallowNullValues: const [
      'reason',
      'targetOpenReportCount',
      'status',
      'createdAt',
    ],
  );
  return AdminReport(
    id: AdminReport._read_id(json['id']),
    reporterId: AdminReport._read_reporterId(json['reporterId']),
    targetUserId: AdminReport._read_targetUserId(json['targetUserId']),
    groupId: !json.containsKey('groupId')
        ? null
        : AdminReport._read_groupId(json['groupId']),
    reason: AdminReport._read_reason(json['reason']),
    details: json['details'] as String?,
    evidence: json['evidence'] == null
        ? null
        : AdminReportEvidence.fromJson(
            json['evidence'] as Map<String, dynamic>,
          ),
    targetOpenReportCount: AdminReport._read_targetOpenReportCount(
      json['targetOpenReportCount'],
    ),
    status: AdminReport._read_status(json['status']),
    resolution: json['resolution'] == null
        ? null
        : AdminReportResolution.fromJson(
            json['resolution'] as Map<String, dynamic>,
          ),
    createdAt: AdminReport._read_createdAt(json['createdAt']),
    additionalProperties:
        AdminReport._extras(json, 'additionalProperties') == null
        ? const {}
        : AdminReport._readExtras(
            AdminReport._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AdminReportToJson(AdminReport instance) =>
    <String, dynamic>{
      'id': AdminReport._write_id(instance.id),
      'reporterId': AdminReport._write_reporterId(instance.reporterId),
      'targetUserId': AdminReport._write_targetUserId(instance.targetUserId),
      if (instance.groupId case final $value?)
        'groupId': AdminReport._write_groupId($value),
      'reason': ?AdminReport._write_reason(instance.reason),
      'details': ?instance.details,
      'evidence': ?instance.evidence?.toJson(),
      'targetOpenReportCount': ?AdminReport._write_targetOpenReportCount(
        instance.targetOpenReportCount,
      ),
      'status': ?AdminReport._write_status(instance.status),
      'resolution': ?instance.resolution?.toJson(),
      'createdAt': ?AdminReport._write_createdAt(instance.createdAt),
    };

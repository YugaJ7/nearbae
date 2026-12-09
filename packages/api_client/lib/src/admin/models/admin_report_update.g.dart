// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_report_update.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminReportUpdate _$AdminReportUpdateFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['status', 'action', 'note'],
    requiredKeys: const ['status', 'action'],
    disallowNullValues: const ['status', 'action', 'note'],
  );
  return AdminReportUpdate(
    status: AdminReportUpdate._read_status(json['status']),
    action: AdminReportUpdate._read_action(json['action']),
    note: json['note'] as String?,
  );
}

Map<String, dynamic> _$AdminReportUpdateToJson(AdminReportUpdate instance) =>
    <String, dynamic>{
      'status': ?AdminReportUpdate._write_status(instance.status),
      'action': ?AdminReportUpdate._write_action(instance.action),
      'note': ?instance.note,
    };

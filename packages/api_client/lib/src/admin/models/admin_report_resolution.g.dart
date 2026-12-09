// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_report_resolution.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminReportResolution _$AdminReportResolutionFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, disallowNullValues: const ['action', 'note', 'resolvedAt']);
  return AdminReportResolution(
    action: AdminReportResolution._read_action(json['action']),
    note: json['note'] as String?,
    adminId: !json.containsKey('adminId')
        ? null
        : AdminReportResolution._read_adminId(json['adminId']),
    resolvedAt: AdminReportResolution._read_resolvedAt(json['resolvedAt']),
    additionalProperties:
        AdminReportResolution._extras(json, 'additionalProperties') == null
        ? const {}
        : AdminReportResolution._readExtras(
            AdminReportResolution._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AdminReportResolutionToJson(
  AdminReportResolution instance,
) => <String, dynamic>{
  'action': ?AdminReportResolution._write_action(instance.action),
  'note': ?instance.note,
  if (instance.adminId case final $value?)
    'adminId': AdminReportResolution._write_adminId($value),
  'resolvedAt': ?AdminReportResolution._write_resolvedAt(instance.resolvedAt),
};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_report_page.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminReportPage _$AdminReportPageFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['items', 'nextBefore'],
    disallowNullValues: const ['items'],
  );
  return AdminReportPage(
    items: (json['items'] as List<dynamic>)
        .map((e) => AdminReport.fromJson(e as Map<String, dynamic>))
        .toList(),
    nextBefore: AdminReportPage._read_nextBefore(json['nextBefore']),
    additionalProperties:
        AdminReportPage._extras(json, 'additionalProperties') == null
        ? const {}
        : AdminReportPage._readExtras(
            AdminReportPage._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AdminReportPageToJson(AdminReportPage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'nextBefore': AdminReportPage._write_nextBefore(instance.nextBefore),
    };

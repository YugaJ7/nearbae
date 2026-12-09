// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_created.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportCreated _$ReportCreatedFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'status'],
    disallowNullValues: const ['status'],
  );
  return ReportCreated(
    id: ReportCreated._read_id(json['id']),
    status: ReportCreated._read_status(json['status']),
    additionalProperties:
        ReportCreated._extras(json, 'additionalProperties') == null
        ? const {}
        : ReportCreated._readExtras(
            ReportCreated._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ReportCreatedToJson(ReportCreated instance) =>
    <String, dynamic>{
      'id': ReportCreated._write_id(instance.id),
      'status': ?ReportCreated._write_status(instance.status),
    };

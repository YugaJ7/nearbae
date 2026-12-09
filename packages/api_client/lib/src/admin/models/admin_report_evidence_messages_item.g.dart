// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_report_evidence_messages_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminReportEvidenceMessagesItem _$AdminReportEvidenceMessagesItemFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(json, disallowNullValues: const ['body', 'createdAt']);
  return AdminReportEvidenceMessagesItem(
    senderId: !json.containsKey('senderId')
        ? null
        : AdminReportEvidenceMessagesItem._read_senderId(json['senderId']),
    body: json['body'] as String?,
    createdAt: AdminReportEvidenceMessagesItem._read_createdAt(
      json['createdAt'],
    ),
    additionalProperties:
        AdminReportEvidenceMessagesItem._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : AdminReportEvidenceMessagesItem._readExtras(
            AdminReportEvidenceMessagesItem._extras(
              json,
              'additionalProperties',
            ),
          ),
  );
}

Map<String, dynamic> _$AdminReportEvidenceMessagesItemToJson(
  AdminReportEvidenceMessagesItem instance,
) => <String, dynamic>{
  if (instance.senderId case final $value?)
    'senderId': AdminReportEvidenceMessagesItem._write_senderId($value),
  'body': ?instance.body,
  'createdAt': ?AdminReportEvidenceMessagesItem._write_createdAt(
    instance.createdAt,
  ),
};

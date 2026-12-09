// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_report_evidence.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminReportEvidence _$AdminReportEvidenceFromJson(Map<String, dynamic> json) {
  $checkKeys(json, disallowNullValues: const ['messages']);
  return AdminReportEvidence(
    messages: (json['messages'] as List<dynamic>?)
        ?.map(
          (e) => AdminReportEvidenceMessagesItem.fromJson(
            e as Map<String, dynamic>,
          ),
        )
        .toList(),
    additionalProperties:
        AdminReportEvidence._extras(json, 'additionalProperties') == null
        ? const {}
        : AdminReportEvidence._readExtras(
            AdminReportEvidence._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AdminReportEvidenceToJson(
  AdminReportEvidence instance,
) => <String, dynamic>{
  'messages': ?instance.messages?.map((e) => e.toJson()).toList(),
};

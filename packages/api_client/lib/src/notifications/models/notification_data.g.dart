// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_data.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationData _$NotificationDataFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['route'],
    disallowNullValues: const ['route'],
  );
  return NotificationData(
    route: json['route'] as String,
    groupId: !json.containsKey('groupId')
        ? null
        : NotificationData._read_groupId(json['groupId']),
    requestId: !json.containsKey('requestId')
        ? null
        : NotificationData._read_requestId(json['requestId']),
    runId: !json.containsKey('runId')
        ? null
        : NotificationData._read_runId(json['runId']),
    intentId: !json.containsKey('intentId')
        ? null
        : NotificationData._read_intentId(json['intentId']),
    additionalProperties:
        NotificationData._extras(json, 'additionalProperties') == null
        ? const {}
        : NotificationData._readExtras(
            NotificationData._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$NotificationDataToJson(NotificationData instance) =>
    <String, dynamic>{
      'route': instance.route,
      if (instance.groupId case final $value?)
        'groupId': NotificationData._write_groupId($value),
      if (instance.requestId case final $value?)
        'requestId': NotificationData._write_requestId($value),
      if (instance.runId case final $value?)
        'runId': NotificationData._write_runId($value),
      if (instance.intentId case final $value?)
        'intentId': NotificationData._write_intentId($value),
    };

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rt_intent_updated.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RtIntentUpdated _$RtIntentUpdatedFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['op', 'intentId', 'status', 'expiresAt'],
    disallowNullValues: const ['op', 'status', 'expiresAt', 'minutesLeft'],
  );
  return RtIntentUpdated(
    op: RtIntentUpdated._read_op(json['op']),
    intentId: RtIntentUpdated._read_intentId(json['intentId']),
    status: RtIntentUpdated._read_status(json['status']),
    expiresAt: RtIntentUpdated._read_expiresAt(json['expiresAt']),
    groupId: !json.containsKey('groupId')
        ? null
        : RtIntentUpdated._read_groupId(json['groupId']),
    minutesLeft: RtIntentUpdated._read_minutesLeft(json['minutesLeft']),
    additionalProperties:
        RtIntentUpdated._extras(json, 'additionalProperties') == null
        ? const {}
        : RtIntentUpdated._readExtras(
            RtIntentUpdated._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RtIntentUpdatedToJson(RtIntentUpdated instance) =>
    <String, dynamic>{
      'op': ?RtIntentUpdated._write_op(instance.op),
      'intentId': RtIntentUpdated._write_intentId(instance.intentId),
      'status': ?RtIntentUpdated._write_status(instance.status),
      'expiresAt': ?RtIntentUpdated._write_expiresAt(instance.expiresAt),
      if (instance.groupId case final $value?)
        'groupId': RtIntentUpdated._write_groupId($value),
      'minutesLeft': ?RtIntentUpdated._write_minutesLeft(instance.minutesLeft),
    };

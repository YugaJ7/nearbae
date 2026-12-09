// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rt_request_updated.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RtRequestUpdated _$RtRequestUpdatedFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['requestId', 'status', 'counterpart'],
    disallowNullValues: const ['status', 'cancelReason', 'counterpart'],
  );
  return RtRequestUpdated(
    requestId: RtRequestUpdated._read_requestId(json['requestId']),
    status: RtRequestUpdated._read_status(json['status']),
    cancelReason: RtRequestUpdated._read_cancelReason(json['cancelReason']),
    groupId: !json.containsKey('groupId')
        ? null
        : RtRequestUpdated._read_groupId(json['groupId']),
    counterpart: RtCounterpart.fromJson(
      json['counterpart'] as Map<String, dynamic>,
    ),
    additionalProperties:
        RtRequestUpdated._extras(json, 'additionalProperties') == null
        ? const {}
        : RtRequestUpdated._readExtras(
            RtRequestUpdated._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RtRequestUpdatedToJson(
  RtRequestUpdated instance,
) => <String, dynamic>{
  'requestId': RtRequestUpdated._write_requestId(instance.requestId),
  'status': ?RtRequestUpdated._write_status(instance.status),
  'cancelReason': ?RtRequestUpdated._write_cancelReason(instance.cancelReason),
  if (instance.groupId case final $value?)
    'groupId': RtRequestUpdated._write_groupId($value),
  'counterpart': instance.counterpart.toJson(),
};

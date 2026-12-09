// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rt_request_updated_event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RtRequestUpdatedEvent _$RtRequestUpdatedEventFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['eventId', 'v', 'sentAt', 'data'],
    disallowNullValues: const ['eventId', 'v', 'sentAt', 'data'],
  );
  return RtRequestUpdatedEvent(
    eventId: json['eventId'] as String,
    v: RtRequestUpdatedEvent._read_v(json['v']),
    sentAt: RtRequestUpdatedEvent._read_sentAt(json['sentAt']),
    data: RtRequestUpdated.fromJson(json['data'] as Map<String, dynamic>),
    additionalProperties:
        RtRequestUpdatedEvent._extras(json, 'additionalProperties') == null
        ? const {}
        : RtRequestUpdatedEvent._readExtras(
            RtRequestUpdatedEvent._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RtRequestUpdatedEventToJson(
  RtRequestUpdatedEvent instance,
) => <String, dynamic>{
  'eventId': instance.eventId,
  'v': ?RtRequestUpdatedEvent._write_v(instance.v),
  'sentAt': ?RtRequestUpdatedEvent._write_sentAt(instance.sentAt),
  'data': instance.data.toJson(),
};

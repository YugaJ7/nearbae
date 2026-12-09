// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rt_request_incoming_event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RtRequestIncomingEvent _$RtRequestIncomingEventFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['eventId', 'v', 'sentAt', 'data'],
    disallowNullValues: const ['eventId', 'v', 'sentAt', 'data'],
  );
  return RtRequestIncomingEvent(
    eventId: json['eventId'] as String,
    v: RtRequestIncomingEvent._read_v(json['v']),
    sentAt: RtRequestIncomingEvent._read_sentAt(json['sentAt']),
    data: RtRequestIncoming.fromJson(json['data'] as Map<String, dynamic>),
    additionalProperties:
        RtRequestIncomingEvent._extras(json, 'additionalProperties') == null
        ? const {}
        : RtRequestIncomingEvent._readExtras(
            RtRequestIncomingEvent._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RtRequestIncomingEventToJson(
  RtRequestIncomingEvent instance,
) => <String, dynamic>{
  'eventId': instance.eventId,
  'v': ?RtRequestIncomingEvent._write_v(instance.v),
  'sentAt': ?RtRequestIncomingEvent._write_sentAt(instance.sentAt),
  'data': instance.data.toJson(),
};

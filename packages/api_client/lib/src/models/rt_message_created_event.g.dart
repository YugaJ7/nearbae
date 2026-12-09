// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rt_message_created_event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RtMessageCreatedEvent _$RtMessageCreatedEventFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['eventId', 'v', 'sentAt', 'data'],
    disallowNullValues: const ['eventId', 'v', 'sentAt', 'data'],
  );
  return RtMessageCreatedEvent(
    eventId: json['eventId'] as String,
    v: RtMessageCreatedEvent._read_v(json['v']),
    sentAt: RtMessageCreatedEvent._read_sentAt(json['sentAt']),
    data: RtMessageCreated.fromJson(json['data'] as Map<String, dynamic>),
    additionalProperties:
        RtMessageCreatedEvent._extras(json, 'additionalProperties') == null
        ? const {}
        : RtMessageCreatedEvent._readExtras(
            RtMessageCreatedEvent._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RtMessageCreatedEventToJson(
  RtMessageCreatedEvent instance,
) => <String, dynamic>{
  'eventId': instance.eventId,
  'v': ?RtMessageCreatedEvent._write_v(instance.v),
  'sentAt': ?RtMessageCreatedEvent._write_sentAt(instance.sentAt),
  'data': instance.data.toJson(),
};

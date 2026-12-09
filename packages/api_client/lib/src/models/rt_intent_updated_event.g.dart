// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rt_intent_updated_event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RtIntentUpdatedEvent _$RtIntentUpdatedEventFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['eventId', 'v', 'sentAt', 'data'],
    disallowNullValues: const ['eventId', 'v', 'sentAt', 'data'],
  );
  return RtIntentUpdatedEvent(
    eventId: json['eventId'] as String,
    v: RtIntentUpdatedEvent._read_v(json['v']),
    sentAt: RtIntentUpdatedEvent._read_sentAt(json['sentAt']),
    data: RtIntentUpdated.fromJson(json['data'] as Map<String, dynamic>),
    additionalProperties:
        RtIntentUpdatedEvent._extras(json, 'additionalProperties') == null
        ? const {}
        : RtIntentUpdatedEvent._readExtras(
            RtIntentUpdatedEvent._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RtIntentUpdatedEventToJson(
  RtIntentUpdatedEvent instance,
) => <String, dynamic>{
  'eventId': instance.eventId,
  'v': ?RtIntentUpdatedEvent._write_v(instance.v),
  'sentAt': ?RtIntentUpdatedEvent._write_sentAt(instance.sentAt),
  'data': instance.data.toJson(),
};

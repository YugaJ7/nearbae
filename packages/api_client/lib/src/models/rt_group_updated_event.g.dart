// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rt_group_updated_event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RtGroupUpdatedEvent _$RtGroupUpdatedEventFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['eventId', 'v', 'sentAt', 'data'],
    disallowNullValues: const ['eventId', 'v', 'sentAt', 'data'],
  );
  return RtGroupUpdatedEvent(
    eventId: json['eventId'] as String,
    v: RtGroupUpdatedEvent._read_v(json['v']),
    sentAt: RtGroupUpdatedEvent._read_sentAt(json['sentAt']),
    data: RtGroupUpdated.fromJson(json['data'] as Map<String, dynamic>),
    additionalProperties:
        RtGroupUpdatedEvent._extras(json, 'additionalProperties') == null
        ? const {}
        : RtGroupUpdatedEvent._readExtras(
            RtGroupUpdatedEvent._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RtGroupUpdatedEventToJson(
  RtGroupUpdatedEvent instance,
) => <String, dynamic>{
  'eventId': instance.eventId,
  'v': ?RtGroupUpdatedEvent._write_v(instance.v),
  'sentAt': ?RtGroupUpdatedEvent._write_sentAt(instance.sentAt),
  'data': instance.data.toJson(),
};

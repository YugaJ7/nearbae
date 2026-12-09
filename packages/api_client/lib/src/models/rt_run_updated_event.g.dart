// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rt_run_updated_event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RtRunUpdatedEvent _$RtRunUpdatedEventFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['eventId', 'v', 'sentAt', 'data'],
    disallowNullValues: const ['eventId', 'v', 'sentAt', 'data'],
  );
  return RtRunUpdatedEvent(
    eventId: json['eventId'] as String,
    v: RtRunUpdatedEvent._read_v(json['v']),
    sentAt: RtRunUpdatedEvent._read_sentAt(json['sentAt']),
    data: RtRunUpdated.fromJson(json['data'] as Map<String, dynamic>),
    additionalProperties:
        RtRunUpdatedEvent._extras(json, 'additionalProperties') == null
        ? const {}
        : RtRunUpdatedEvent._readExtras(
            RtRunUpdatedEvent._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RtRunUpdatedEventToJson(RtRunUpdatedEvent instance) =>
    <String, dynamic>{
      'eventId': instance.eventId,
      'v': ?RtRunUpdatedEvent._write_v(instance.v),
      'sentAt': ?RtRunUpdatedEvent._write_sentAt(instance.sentAt),
      'data': instance.data.toJson(),
    };

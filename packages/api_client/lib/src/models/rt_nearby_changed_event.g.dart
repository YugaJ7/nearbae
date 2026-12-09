// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rt_nearby_changed_event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RtNearbyChangedEvent _$RtNearbyChangedEventFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['eventId', 'v', 'sentAt', 'data'],
    disallowNullValues: const ['eventId', 'v', 'sentAt', 'data'],
  );
  return RtNearbyChangedEvent(
    eventId: json['eventId'] as String,
    v: RtNearbyChangedEvent._read_v(json['v']),
    sentAt: RtNearbyChangedEvent._read_sentAt(json['sentAt']),
    data: RtNearbyChanged.fromJson(json['data'] as Map<String, dynamic>),
    additionalProperties:
        RtNearbyChangedEvent._extras(json, 'additionalProperties') == null
        ? const {}
        : RtNearbyChangedEvent._readExtras(
            RtNearbyChangedEvent._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RtNearbyChangedEventToJson(
  RtNearbyChangedEvent instance,
) => <String, dynamic>{
  'eventId': instance.eventId,
  'v': ?RtNearbyChangedEvent._write_v(instance.v),
  'sentAt': ?RtNearbyChangedEvent._write_sentAt(instance.sentAt),
  'data': instance.data.toJson(),
};

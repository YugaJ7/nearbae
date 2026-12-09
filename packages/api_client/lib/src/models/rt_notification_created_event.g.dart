// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rt_notification_created_event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RtNotificationCreatedEvent _$RtNotificationCreatedEventFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['eventId', 'v', 'sentAt', 'data'],
    disallowNullValues: const ['eventId', 'v', 'sentAt', 'data'],
  );
  return RtNotificationCreatedEvent(
    eventId: json['eventId'] as String,
    v: RtNotificationCreatedEvent._read_v(json['v']),
    sentAt: RtNotificationCreatedEvent._read_sentAt(json['sentAt']),
    data: RtNotificationCreated.fromJson(json['data'] as Map<String, dynamic>),
    additionalProperties:
        RtNotificationCreatedEvent._extras(json, 'additionalProperties') == null
        ? const {}
        : RtNotificationCreatedEvent._readExtras(
            RtNotificationCreatedEvent._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RtNotificationCreatedEventToJson(
  RtNotificationCreatedEvent instance,
) => <String, dynamic>{
  'eventId': instance.eventId,
  'v': ?RtNotificationCreatedEvent._write_v(instance.v),
  'sentAt': ?RtNotificationCreatedEvent._write_sentAt(instance.sentAt),
  'data': instance.data.toJson(),
};

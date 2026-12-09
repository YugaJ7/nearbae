// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rt_session_revoked_event.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RtSessionRevokedEvent _$RtSessionRevokedEventFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['eventId', 'v', 'sentAt', 'data'],
    disallowNullValues: const ['eventId', 'v', 'sentAt', 'data'],
  );
  return RtSessionRevokedEvent(
    eventId: json['eventId'] as String,
    v: RtSessionRevokedEvent._read_v(json['v']),
    sentAt: RtSessionRevokedEvent._read_sentAt(json['sentAt']),
    data: RtSessionRevoked.fromJson(json['data'] as Map<String, dynamic>),
    additionalProperties:
        RtSessionRevokedEvent._extras(json, 'additionalProperties') == null
        ? const {}
        : RtSessionRevokedEvent._readExtras(
            RtSessionRevokedEvent._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RtSessionRevokedEventToJson(
  RtSessionRevokedEvent instance,
) => <String, dynamic>{
  'eventId': instance.eventId,
  'v': ?RtSessionRevokedEvent._write_v(instance.v),
  'sentAt': ?RtSessionRevokedEvent._write_sentAt(instance.sentAt),
  'data': instance.data.toJson(),
};

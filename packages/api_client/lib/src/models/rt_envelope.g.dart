// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rt_envelope.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RtEnvelope _$RtEnvelopeFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['eventId', 'v', 'sentAt'],
    disallowNullValues: const ['eventId', 'v', 'sentAt'],
  );
  return RtEnvelope(
    eventId: json['eventId'] as String,
    v: RtEnvelope._read_v(json['v']),
    sentAt: RtEnvelope._read_sentAt(json['sentAt']),
    additionalProperties:
        RtEnvelope._extras(json, 'additionalProperties') == null
        ? const {}
        : RtEnvelope._readExtras(
            RtEnvelope._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RtEnvelopeToJson(RtEnvelope instance) =>
    <String, dynamic>{
      'eventId': instance.eventId,
      'v': ?RtEnvelope._write_v(instance.v),
      'sentAt': ?RtEnvelope._write_sentAt(instance.sentAt),
    };

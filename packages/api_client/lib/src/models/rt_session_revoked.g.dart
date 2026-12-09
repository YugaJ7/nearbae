// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rt_session_revoked.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RtSessionRevoked _$RtSessionRevokedFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['reason'],
    disallowNullValues: const ['reason'],
  );
  return RtSessionRevoked(
    reason: RtSessionRevoked._read_reason(json['reason']),
    additionalProperties:
        RtSessionRevoked._extras(json, 'additionalProperties') == null
        ? const {}
        : RtSessionRevoked._readExtras(
            RtSessionRevoked._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RtSessionRevokedToJson(RtSessionRevoked instance) =>
    <String, dynamic>{
      'reason': ?RtSessionRevoked._write_reason(instance.reason),
    };

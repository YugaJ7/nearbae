// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rt_request_incoming.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RtRequestIncoming _$RtRequestIncomingFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'requestId',
      'expiresAt',
      'from',
      'distanceM',
      'platform',
      'fromCartValueInr',
      'fromGapInr',
      'groupId',
    ],
    disallowNullValues: const [
      'expiresAt',
      'from',
      'distanceM',
      'platform',
      'fromCartValueInr',
      'fromGapInr',
    ],
  );
  return RtRequestIncoming(
    requestId: RtRequestIncoming._read_requestId(json['requestId']),
    expiresAt: RtRequestIncoming._read_expiresAt(json['expiresAt']),
    from: PublicUser.fromJson(json['from'] as Map<String, dynamic>),
    distanceM: RtRequestIncoming._read_distanceM(json['distanceM']),
    platform: RtRequestIncoming._read_platform(json['platform']),
    fromCartValueInr: RtRequestIncoming._read_fromCartValueInr(
      json['fromCartValueInr'],
    ),
    fromGapInr: RtRequestIncoming._read_fromGapInr(json['fromGapInr']),
    groupId: RtRequestIncoming._read_groupId(json['groupId']),
    additionalProperties:
        RtRequestIncoming._extras(json, 'additionalProperties') == null
        ? const {}
        : RtRequestIncoming._readExtras(
            RtRequestIncoming._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RtRequestIncomingToJson(RtRequestIncoming instance) =>
    <String, dynamic>{
      'requestId': RtRequestIncoming._write_requestId(instance.requestId),
      'expiresAt': ?RtRequestIncoming._write_expiresAt(instance.expiresAt),
      'from': instance.from.toJson(),
      'distanceM': ?RtRequestIncoming._write_distanceM(instance.distanceM),
      'platform': ?RtRequestIncoming._write_platform(instance.platform),
      'fromCartValueInr': ?RtRequestIncoming._write_fromCartValueInr(
        instance.fromCartValueInr,
      ),
      'fromGapInr': ?RtRequestIncoming._write_fromGapInr(instance.fromGapInr),
      'groupId': RtRequestIncoming._write_groupId(instance.groupId),
    };

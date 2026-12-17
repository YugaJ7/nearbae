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
      'fromMode',
      'toMode',
      'platform',
      'amountInr',
      'cartBeforeInr',
      'cartAfterInr',
      'overFreeDeliveryInr',
      'groupId',
    ],
    disallowNullValues: const [
      'expiresAt',
      'from',
      'distanceM',
      'fromMode',
      'toMode',
      'platform',
      'amountInr',
    ],
  );
  return RtRequestIncoming(
    requestId: RtRequestIncoming._read_requestId(json['requestId']),
    expiresAt: RtRequestIncoming._read_expiresAt(json['expiresAt']),
    from: PublicUser.fromJson(json['from'] as Map<String, dynamic>),
    distanceM: RtRequestIncoming._read_distanceM(json['distanceM']),
    fromMode: RtRequestIncoming._read_fromMode(json['fromMode']),
    toMode: RtRequestIncoming._read_toMode(json['toMode']),
    platform: RtRequestIncoming._read_platform(json['platform']),
    amountInr: RtRequestIncoming._read_amountInr(json['amountInr']),
    cartBeforeInr: RtRequestIncoming._read_cartBeforeInr(json['cartBeforeInr']),
    cartAfterInr: RtRequestIncoming._read_cartAfterInr(json['cartAfterInr']),
    overFreeDeliveryInr: RtRequestIncoming._read_overFreeDeliveryInr(
      json['overFreeDeliveryInr'],
    ),
    groupId: RtRequestIncoming._read_groupId(json['groupId']),
    additionalProperties:
        RtRequestIncoming._extras(json, 'additionalProperties') == null
        ? const {}
        : RtRequestIncoming._readExtras(
            RtRequestIncoming._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RtRequestIncomingToJson(
  RtRequestIncoming instance,
) => <String, dynamic>{
  'requestId': RtRequestIncoming._write_requestId(instance.requestId),
  'expiresAt': ?RtRequestIncoming._write_expiresAt(instance.expiresAt),
  'from': instance.from.toJson(),
  'distanceM': ?RtRequestIncoming._write_distanceM(instance.distanceM),
  'fromMode': ?RtRequestIncoming._write_fromMode(instance.fromMode),
  'toMode': ?RtRequestIncoming._write_toMode(instance.toMode),
  'platform': ?RtRequestIncoming._write_platform(instance.platform),
  'amountInr': ?RtRequestIncoming._write_amountInr(instance.amountInr),
  'cartBeforeInr': RtRequestIncoming._write_cartBeforeInr(
    instance.cartBeforeInr,
  ),
  'cartAfterInr': RtRequestIncoming._write_cartAfterInr(instance.cartAfterInr),
  'overFreeDeliveryInr': RtRequestIncoming._write_overFreeDeliveryInr(
    instance.overFreeDeliveryInr,
  ),
  'groupId': RtRequestIncoming._write_groupId(instance.groupId),
};

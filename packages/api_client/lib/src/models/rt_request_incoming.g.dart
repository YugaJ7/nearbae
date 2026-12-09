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
      'item',
      'cartBeforeInr',
      'cartAfterInr',
      'overFreeDeliveryInr',
      'groupId',
    ],
    disallowNullValues: const [
      'expiresAt',
      'from',
      'distanceM',
      'platform',
      'item',
    ],
  );
  return RtRequestIncoming(
    requestId: RtRequestIncoming._read_requestId(json['requestId']),
    expiresAt: RtRequestIncoming._read_expiresAt(json['expiresAt']),
    from: PublicUser.fromJson(json['from'] as Map<String, dynamic>),
    distanceM: RtRequestIncoming._read_distanceM(json['distanceM']),
    platform: RtRequestIncoming._read_platform(json['platform']),
    item: ItemSnapshot.fromJson(json['item'] as Map<String, dynamic>),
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
  'platform': ?RtRequestIncoming._write_platform(instance.platform),
  'item': instance.item.toJson(),
  'cartBeforeInr': RtRequestIncoming._write_cartBeforeInr(
    instance.cartBeforeInr,
  ),
  'cartAfterInr': RtRequestIncoming._write_cartAfterInr(instance.cartAfterInr),
  'overFreeDeliveryInr': RtRequestIncoming._write_overFreeDeliveryInr(
    instance.overFreeDeliveryInr,
  ),
  'groupId': RtRequestIncoming._write_groupId(instance.groupId),
};

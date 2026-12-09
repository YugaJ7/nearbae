// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Request _$RequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'from',
      'to',
      'platform',
      'item',
      'distanceM',
      'status',
      'expiresAt',
      'createdAt',
    ],
    disallowNullValues: const [
      'from',
      'to',
      'platform',
      'item',
      'distanceM',
      'status',
      'expiresAt',
      'createdAt',
    ],
  );
  return Request(
    id: Request._read_id(json['id']),
    from: PublicUser.fromJson(json['from'] as Map<String, dynamic>),
    to: PublicUser.fromJson(json['to'] as Map<String, dynamic>),
    platform: Request._read_platform(json['platform']),
    item: ItemSnapshot.fromJson(json['item'] as Map<String, dynamic>),
    distanceM: Request._read_distanceM(json['distanceM']),
    cartBeforeInr: Request._read_cartBeforeInr(json['cartBeforeInr']),
    cartAfterInr: Request._read_cartAfterInr(json['cartAfterInr']),
    overFreeDeliveryInr: Request._read_overFreeDeliveryInr(
      json['overFreeDeliveryInr'],
    ),
    groupId: !json.containsKey('groupId')
        ? null
        : Request._read_groupId(json['groupId']),
    status: Request._read_status(json['status']),
    cancelReason: Request._read_cancelReason(json['cancelReason']),
    expiresAt: Request._read_expiresAt(json['expiresAt']),
    respondedAt: Request._read_respondedAt(json['respondedAt']),
    createdAt: Request._read_createdAt(json['createdAt']),
    additionalProperties: Request._extras(json, 'additionalProperties') == null
        ? const {}
        : Request._readExtras(Request._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$RequestToJson(Request instance) => <String, dynamic>{
  'id': Request._write_id(instance.id),
  'from': instance.from.toJson(),
  'to': instance.to.toJson(),
  'platform': ?Request._write_platform(instance.platform),
  'item': instance.item.toJson(),
  'distanceM': ?Request._write_distanceM(instance.distanceM),
  'cartBeforeInr': ?Request._write_cartBeforeInr(instance.cartBeforeInr),
  'cartAfterInr': ?Request._write_cartAfterInr(instance.cartAfterInr),
  'overFreeDeliveryInr': ?Request._write_overFreeDeliveryInr(
    instance.overFreeDeliveryInr,
  ),
  if (instance.groupId case final $value?)
    'groupId': Request._write_groupId($value),
  'status': ?Request._write_status(instance.status),
  'cancelReason': ?Request._write_cancelReason(instance.cancelReason),
  'expiresAt': ?Request._write_expiresAt(instance.expiresAt),
  'respondedAt': ?Request._write_respondedAt(instance.respondedAt),
  'createdAt': ?Request._write_createdAt(instance.createdAt),
};

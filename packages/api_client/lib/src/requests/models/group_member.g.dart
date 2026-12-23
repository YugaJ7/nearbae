// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'group_member.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GroupMember _$GroupMemberFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'user',
      'role',
      'state',
      'items',
      'cartValueInr',
      'gapInr',
      'shareInr',
      'payment',
      'itemUnavailable',
      'receivedAt',
    ],
    disallowNullValues: const [
      'user',
      'role',
      'state',
      'items',
      'payment',
      'itemUnavailable',
      'joinedAt',
    ],
  );
  return GroupMember(
    user: PublicUser.fromJson(json['user'] as Map<String, dynamic>),
    role: GroupMember._read_role(json['role']),
    state: GroupMember._read_state(json['state']),
    items: (json['items'] as List<dynamic>)
        .map((e) => GroupItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    cartValueInr: GroupMember._read_cartValueInr(json['cartValueInr']),
    gapInr: GroupMember._read_gapInr(json['gapInr']),
    shareInr: GroupMember._read_shareInr(json['shareInr']),
    payment: MemberPayment.fromJson(json['payment'] as Map<String, dynamic>),
    itemUnavailable: json['itemUnavailable'] as bool,
    receivedAt: GroupMember._read_receivedAt(json['receivedAt']),
    joinedAt: GroupMember._read_joinedAt(json['joinedAt']),
    leftAt: GroupMember._read_leftAt(json['leftAt']),
    additionalProperties:
        GroupMember._extras(json, 'additionalProperties') == null
        ? const {}
        : GroupMember._readExtras(
            GroupMember._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$GroupMemberToJson(GroupMember instance) =>
    <String, dynamic>{
      'user': instance.user.toJson(),
      'role': ?GroupMember._write_role(instance.role),
      'state': ?GroupMember._write_state(instance.state),
      'items': instance.items.map((e) => e.toJson()).toList(),
      'cartValueInr': GroupMember._write_cartValueInr(instance.cartValueInr),
      'gapInr': GroupMember._write_gapInr(instance.gapInr),
      'shareInr': GroupMember._write_shareInr(instance.shareInr),
      'payment': instance.payment.toJson(),
      'itemUnavailable': instance.itemUnavailable,
      'receivedAt': GroupMember._write_receivedAt(instance.receivedAt),
      'joinedAt': ?GroupMember._write_joinedAt(instance.joinedAt),
      'leftAt': ?GroupMember._write_leftAt(instance.leftAt),
    };

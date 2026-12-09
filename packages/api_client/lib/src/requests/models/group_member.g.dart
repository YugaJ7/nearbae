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
      'item',
      'shareInr',
      'payment',
      'itemUnavailable',
      'receivedAt',
    ],
    disallowNullValues: const [
      'user',
      'role',
      'state',
      'payment',
      'itemUnavailable',
      'joinedAt',
    ],
  );
  return GroupMember(
    user: PublicUser.fromJson(json['user'] as Map<String, dynamic>),
    role: GroupMember._read_role(json['role']),
    state: GroupMember._read_state(json['state']),
    item: json['item'] == null
        ? null
        : ItemSnapshot.fromJson(json['item'] as Map<String, dynamic>),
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
      'item': instance.item?.toJson(),
      'shareInr': GroupMember._write_shareInr(instance.shareInr),
      'payment': instance.payment.toJson(),
      'itemUnavailable': instance.itemUnavailable,
      'receivedAt': GroupMember._write_receivedAt(instance.receivedAt),
      'joinedAt': ?GroupMember._write_joinedAt(instance.joinedAt),
      'leftAt': ?GroupMember._write_leftAt(instance.leftAt),
    };

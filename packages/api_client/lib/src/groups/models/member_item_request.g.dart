// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member_item_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MemberItemRequest _$MemberItemRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['item', 'shareInr'],
    requiredKeys: const ['item', 'shareInr'],
    disallowNullValues: const ['item', 'shareInr'],
  );
  return MemberItemRequest(
    item: ItemSnapshot.fromJson(json['item'] as Map<String, dynamic>),
    shareInr: MemberItemRequest._read_shareInr(json['shareInr']),
  );
}

Map<String, dynamic> _$MemberItemRequestToJson(MemberItemRequest instance) =>
    <String, dynamic>{
      'item': instance.item.toJson(),
      'shareInr': ?MemberItemRequest._write_shareInr(instance.shareInr),
    };

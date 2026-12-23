// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_history_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderHistoryItem _$OrderHistoryItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'closedAt',
      'platform',
      'origin',
      'groupSize',
      'role',
      'cartValueInr',
      'shareInr',
      'feeSavedInr',
      'coMembers',
    ],
    disallowNullValues: const [
      'closedAt',
      'platform',
      'origin',
      'groupSize',
      'role',
      'coMembers',
    ],
  );
  return OrderHistoryItem(
    id: OrderHistoryItem._read_id(json['id']),
    closedAt: OrderHistoryItem._read_closedAt(json['closedAt']),
    platform: OrderHistoryItem._read_platform(json['platform']),
    origin: OrderHistoryItem._read_origin(json['origin']),
    groupSize: OrderHistoryItem._read_groupSize(json['groupSize']),
    role: OrderHistoryItem._read_role(json['role']),
    cartValueInr: OrderHistoryItem._read_cartValueInr(json['cartValueInr']),
    shareInr: OrderHistoryItem._read_shareInr(json['shareInr']),
    feeSavedInr: OrderHistoryItem._read_feeSavedInr(json['feeSavedInr']),
    coMembers: (json['coMembers'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
    additionalProperties:
        OrderHistoryItem._extras(json, 'additionalProperties') == null
        ? const {}
        : OrderHistoryItem._readExtras(
            OrderHistoryItem._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$OrderHistoryItemToJson(
  OrderHistoryItem instance,
) => <String, dynamic>{
  'id': OrderHistoryItem._write_id(instance.id),
  'closedAt': ?OrderHistoryItem._write_closedAt(instance.closedAt),
  'platform': ?OrderHistoryItem._write_platform(instance.platform),
  'origin': ?OrderHistoryItem._write_origin(instance.origin),
  'groupSize': ?OrderHistoryItem._write_groupSize(instance.groupSize),
  'role': ?OrderHistoryItem._write_role(instance.role),
  'cartValueInr': OrderHistoryItem._write_cartValueInr(instance.cartValueInr),
  'shareInr': OrderHistoryItem._write_shareInr(instance.shareInr),
  'feeSavedInr': OrderHistoryItem._write_feeSavedInr(instance.feeSavedInr),
  'coMembers': instance.coMembers,
};

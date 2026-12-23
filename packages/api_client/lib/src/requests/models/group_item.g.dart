// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'group_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GroupItem _$GroupItemFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['name', 'quantity', 'amountInr'],
    requiredKeys: const ['name', 'quantity'],
    disallowNullValues: const ['name', 'quantity'],
  );
  return GroupItem(
    name: json['name'] as String,
    quantity: GroupItem._read_quantity(json['quantity']),
    amountInr: !json.containsKey('amountInr')
        ? null
        : GroupItem._read_amountInr(json['amountInr']),
  );
}

Map<String, dynamic> _$GroupItemToJson(GroupItem instance) => <String, dynamic>{
  'name': instance.name,
  'quantity': ?GroupItem._write_quantity(instance.quantity),
  if (instance.amountInr case final $value?)
    'amountInr': GroupItem._write_amountInr($value),
};

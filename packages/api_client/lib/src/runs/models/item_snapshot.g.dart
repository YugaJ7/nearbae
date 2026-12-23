// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_snapshot.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ItemSnapshot _$ItemSnapshotFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['name', 'amountInr'],
    disallowNullValues: const ['name', 'amountInr'],
  );
  return ItemSnapshot(
    name: json['name'] as String,
    amountInr: ItemSnapshot._read_amountInr(json['amountInr']),
    additionalProperties:
        ItemSnapshot._extras(json, 'additionalProperties') == null
        ? const {}
        : ItemSnapshot._readExtras(
            ItemSnapshot._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ItemSnapshotToJson(ItemSnapshot instance) =>
    <String, dynamic>{
      'name': instance.name,
      'amountInr': ?ItemSnapshot._write_amountInr(instance.amountInr),
    };

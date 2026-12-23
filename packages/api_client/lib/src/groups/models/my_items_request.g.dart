// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_items_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MyItemsRequest _$MyItemsRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['items', 'shareInr'],
    requiredKeys: const ['items'],
    disallowNullValues: const ['items'],
  );
  return MyItemsRequest(
    items: (json['items'] as List<dynamic>)
        .map((e) => GroupItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    shareInr: !json.containsKey('shareInr')
        ? null
        : MyItemsRequest._read_shareInr(json['shareInr']),
  );
}

Map<String, dynamic> _$MyItemsRequestToJson(MyItemsRequest instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      if (instance.shareInr case final $value?)
        'shareInr': MyItemsRequest._write_shareInr($value),
    };

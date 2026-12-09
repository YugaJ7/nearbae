// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'list_blocks_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ListBlocksResponse200 _$ListBlocksResponse200FromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['items'],
    disallowNullValues: const ['items'],
  );
  return ListBlocksResponse200(
    items: (json['items'] as List<dynamic>)
        .map((e) => Block.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        ListBlocksResponse200._extras(json, 'additionalProperties') == null
        ? const {}
        : ListBlocksResponse200._readExtras(
            ListBlocksResponse200._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ListBlocksResponse200ToJson(
  ListBlocksResponse200 instance,
) => <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};

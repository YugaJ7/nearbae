// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'list_my_circles_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ListMyCirclesResponse200 _$ListMyCirclesResponse200FromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['items'],
    disallowNullValues: const ['items'],
  );
  return ListMyCirclesResponse200(
    items: (json['items'] as List<dynamic>)
        .map((e) => CircleDetail.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        ListMyCirclesResponse200._extras(json, 'additionalProperties') == null
        ? const {}
        : ListMyCirclesResponse200._readExtras(
            ListMyCirclesResponse200._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ListMyCirclesResponse200ToJson(
  ListMyCirclesResponse200 instance,
) => <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};

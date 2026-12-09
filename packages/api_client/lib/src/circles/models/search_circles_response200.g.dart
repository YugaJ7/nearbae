// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_circles_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SearchCirclesResponse200 _$SearchCirclesResponse200FromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['items'],
    disallowNullValues: const ['items'],
  );
  return SearchCirclesResponse200(
    items: (json['items'] as List<dynamic>)
        .map((e) => Circle.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        SearchCirclesResponse200._extras(json, 'additionalProperties') == null
        ? const {}
        : SearchCirclesResponse200._readExtras(
            SearchCirclesResponse200._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$SearchCirclesResponse200ToJson(
  SearchCirclesResponse200 instance,
) => <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};

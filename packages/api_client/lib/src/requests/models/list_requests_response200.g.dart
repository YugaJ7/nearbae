// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'list_requests_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ListRequestsResponse200 _$ListRequestsResponse200FromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['items'],
    disallowNullValues: const ['items'],
  );
  return ListRequestsResponse200(
    items: (json['items'] as List<dynamic>)
        .map((e) => Request.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        ListRequestsResponse200._extras(json, 'additionalProperties') == null
        ? const {}
        : ListRequestsResponse200._readExtras(
            ListRequestsResponse200._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ListRequestsResponse200ToJson(
  ListRequestsResponse200 instance,
) => <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};

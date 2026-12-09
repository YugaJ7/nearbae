// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'list_runs_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ListRunsResponse200 _$ListRunsResponse200FromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['items'],
    disallowNullValues: const ['items'],
  );
  return ListRunsResponse200(
    items: (json['items'] as List<dynamic>)
        .map((e) => Run.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        ListRunsResponse200._extras(json, 'additionalProperties') == null
        ? const {}
        : ListRunsResponse200._readExtras(
            ListRunsResponse200._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ListRunsResponse200ToJson(
  ListRunsResponse200 instance,
) => <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};

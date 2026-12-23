// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'list_rating_prompts_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ListRatingPromptsResponse200 _$ListRatingPromptsResponse200FromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['items'],
    disallowNullValues: const ['items'],
  );
  return ListRatingPromptsResponse200(
    items: (json['items'] as List<dynamic>)
        .map((e) => RatingPrompt.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        ListRatingPromptsResponse200._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : ListRatingPromptsResponse200._readExtras(
            ListRatingPromptsResponse200._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ListRatingPromptsResponse200ToJson(
  ListRatingPromptsResponse200 instance,
) => <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};

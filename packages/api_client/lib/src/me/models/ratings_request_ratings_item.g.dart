// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ratings_request_ratings_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RatingsRequestRatingsItem _$RatingsRequestRatingsItemFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['toUserId', 'positive', 'tags'],
    requiredKeys: const ['toUserId', 'positive'],
    disallowNullValues: const ['positive', 'tags'],
  );
  return RatingsRequestRatingsItem(
    toUserId: RatingsRequestRatingsItem._read_toUserId(json['toUserId']),
    positive: json['positive'] as bool,
    tags: RatingsRequestRatingsItem._read_tags(json['tags']),
  );
}

Map<String, dynamic> _$RatingsRequestRatingsItemToJson(
  RatingsRequestRatingsItem instance,
) => <String, dynamic>{
  'toUserId': RatingsRequestRatingsItem._write_toUserId(instance.toUserId),
  'positive': instance.positive,
  'tags': ?RatingsRequestRatingsItem._write_tags(instance.tags),
};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ratings_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RatingsRequest _$RatingsRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['ratings'],
    requiredKeys: const ['ratings'],
    disallowNullValues: const ['ratings'],
  );
  return RatingsRequest(
    ratings: (json['ratings'] as List<dynamic>)
        .map(
          (e) => RatingsRequestRatingsItem.fromJson(e as Map<String, dynamic>),
        )
        .toList(),
  );
}

Map<String, dynamic> _$RatingsRequestToJson(RatingsRequest instance) =>
    <String, dynamic>{
      'ratings': instance.ratings.map((e) => e.toJson()).toList(),
    };

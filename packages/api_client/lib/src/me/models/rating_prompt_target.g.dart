// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rating_prompt_target.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RatingPromptTarget _$RatingPromptTargetFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['userId', 'firstName', 'avatar'],
    disallowNullValues: const ['firstName', 'avatar'],
  );
  return RatingPromptTarget(
    userId: RatingPromptTarget._read_userId(json['userId']),
    firstName: json['firstName'] as String,
    avatar: Avatar.fromJson(json['avatar'] as Map<String, dynamic>),
    additionalProperties:
        RatingPromptTarget._extras(json, 'additionalProperties') == null
        ? const {}
        : RatingPromptTarget._readExtras(
            RatingPromptTarget._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RatingPromptTargetToJson(RatingPromptTarget instance) =>
    <String, dynamic>{
      'userId': RatingPromptTarget._write_userId(instance.userId),
      'firstName': instance.firstName,
      'avatar': instance.avatar.toJson(),
    };

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rating_prompt.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RatingPrompt _$RatingPromptFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'orderRef',
      'platform',
      'closedAt',
      'expiresAt',
      'targets',
    ],
    disallowNullValues: const [
      'orderRef',
      'platform',
      'closedAt',
      'expiresAt',
      'targets',
    ],
  );
  return RatingPrompt(
    id: RatingPrompt._read_id(json['id']),
    orderRef: json['orderRef'] as String,
    platform: RatingPrompt._read_platform(json['platform']),
    closedAt: RatingPrompt._read_closedAt(json['closedAt']),
    expiresAt: RatingPrompt._read_expiresAt(json['expiresAt']),
    targets: (json['targets'] as List<dynamic>)
        .map((e) => RatingPromptTarget.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        RatingPrompt._extras(json, 'additionalProperties') == null
        ? const {}
        : RatingPrompt._readExtras(
            RatingPrompt._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RatingPromptToJson(RatingPrompt instance) =>
    <String, dynamic>{
      'id': RatingPrompt._write_id(instance.id),
      'orderRef': instance.orderRef,
      'platform': ?RatingPrompt._write_platform(instance.platform),
      'closedAt': ?RatingPrompt._write_closedAt(instance.closedAt),
      'expiresAt': ?RatingPrompt._write_expiresAt(instance.expiresAt),
      'targets': instance.targets.map((e) => e.toJson()).toList(),
    };

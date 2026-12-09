// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_flags.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OnboardingFlags _$OnboardingFlagsFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['legal', 'profile', 'circle'],
    disallowNullValues: const ['legal', 'profile', 'circle'],
  );
  return OnboardingFlags(
    legal: json['legal'] as bool,
    profile: json['profile'] as bool,
    circle: json['circle'] as bool,
    additionalProperties:
        OnboardingFlags._extras(json, 'additionalProperties') == null
        ? const {}
        : OnboardingFlags._readExtras(
            OnboardingFlags._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$OnboardingFlagsToJson(OnboardingFlags instance) =>
    <String, dynamic>{
      'legal': instance.legal,
      'profile': instance.profile,
      'circle': instance.circle,
    };

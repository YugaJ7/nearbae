// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'platform_versions.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlatformVersions _$PlatformVersionsFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['android'],
    disallowNullValues: const ['android', 'ios'],
  );
  return PlatformVersions(
    android: json['android'] as String,
    ios: json['ios'] as String?,
    additionalProperties:
        PlatformVersions._extras(json, 'additionalProperties') == null
        ? const {}
        : PlatformVersions._readExtras(
            PlatformVersions._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PlatformVersionsToJson(PlatformVersions instance) =>
    <String, dynamic>{'android': instance.android, 'ios': ?instance.ios};

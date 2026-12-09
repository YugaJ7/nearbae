// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_config.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppConfig _$AppConfigFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'minSupportedVersion',
      'latestVersion',
      'featureFlags',
      'platforms',
      'defaultFeeSavedInr',
      'webBaseUrl',
      'legal',
    ],
    disallowNullValues: const [
      'minSupportedVersion',
      'latestVersion',
      'featureFlags',
      'platforms',
      'webBaseUrl',
      'legal',
    ],
  );
  return AppConfig(
    minSupportedVersion: PlatformVersions.fromJson(
      json['minSupportedVersion'] as Map<String, dynamic>,
    ),
    latestVersion: PlatformVersions.fromJson(
      json['latestVersion'] as Map<String, dynamic>,
    ),
    featureFlags: Map<String, bool>.from(json['featureFlags'] as Map),
    platforms: (json['platforms'] as List<dynamic>)
        .map((e) => PlatformConfig.fromJson(e as Map<String, dynamic>))
        .toList(),
    defaultFeeSavedInr: AppConfig._read_defaultFeeSavedInr(
      json['defaultFeeSavedInr'],
    ),
    webBaseUrl: json['webBaseUrl'] as String,
    legal: LegalCurrent.fromJson(json['legal'] as Map<String, dynamic>),
    additionalProperties:
        AppConfig._extras(json, 'additionalProperties') == null
        ? const {}
        : AppConfig._readExtras(
            AppConfig._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$AppConfigToJson(AppConfig instance) => <String, dynamic>{
  'minSupportedVersion': instance.minSupportedVersion.toJson(),
  'latestVersion': instance.latestVersion.toJson(),
  'featureFlags': instance.featureFlags,
  'platforms': instance.platforms.map((e) => e.toJson()).toList(),
  'defaultFeeSavedInr': AppConfig._write_defaultFeeSavedInr(
    instance.defaultFeeSavedInr,
  ),
  'webBaseUrl': instance.webBaseUrl,
  'legal': instance.legal.toJson(),
};

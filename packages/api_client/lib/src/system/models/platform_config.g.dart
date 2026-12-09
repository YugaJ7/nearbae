// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'platform_config.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PlatformConfig _$PlatformConfigFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'label', 'androidPackage', 'enabled'],
    disallowNullValues: const ['id', 'label', 'androidPackage', 'enabled'],
  );
  return PlatformConfig(
    id: PlatformConfig._read_id(json['id']),
    label: json['label'] as String,
    androidPackage: json['androidPackage'] as String,
    enabled: json['enabled'] as bool,
    additionalProperties:
        PlatformConfig._extras(json, 'additionalProperties') == null
        ? const {}
        : PlatformConfig._readExtras(
            PlatformConfig._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PlatformConfigToJson(PlatformConfig instance) =>
    <String, dynamic>{
      'id': ?PlatformConfig._write_id(instance.id),
      'label': instance.label,
      'androidPackage': instance.androidPackage,
      'enabled': instance.enabled,
    };

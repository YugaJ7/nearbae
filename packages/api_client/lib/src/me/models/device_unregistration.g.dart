// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_unregistration.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeviceUnregistration _$DeviceUnregistrationFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['token'],
    requiredKeys: const ['token'],
    disallowNullValues: const ['token'],
  );
  return DeviceUnregistration(token: json['token'] as String);
}

Map<String, dynamic> _$DeviceUnregistrationToJson(
  DeviceUnregistration instance,
) => <String, dynamic>{'token': instance.token};

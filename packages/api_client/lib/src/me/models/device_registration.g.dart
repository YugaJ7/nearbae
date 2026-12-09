// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_registration.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeviceRegistration _$DeviceRegistrationFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['token', 'platform', 'appVersion'],
    requiredKeys: const ['token', 'platform', 'appVersion'],
    disallowNullValues: const ['token', 'platform', 'appVersion'],
  );
  return DeviceRegistration(
    token: json['token'] as String,
    platform: DeviceRegistration._read_platform(json['platform']),
    appVersion: json['appVersion'] as String,
  );
}

Map<String, dynamic> _$DeviceRegistrationToJson(DeviceRegistration instance) =>
    <String, dynamic>{
      'token': instance.token,
      'platform': ?DeviceRegistration._write_platform(instance.platform),
      'appVersion': instance.appVersion,
    };

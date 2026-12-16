// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserSettings _$UserSettingsFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['notifications', 'theme'],
    disallowNullValues: const ['notifications', 'theme'],
  );
  return UserSettings(
    notifications: NotificationSettings.fromJson(
      json['notifications'] as Map<String, dynamic>,
    ),
    theme: UserSettings._read_theme(json['theme']),
    additionalProperties:
        UserSettings._extras(json, 'additionalProperties') == null
        ? const {}
        : UserSettings._readExtras(
            UserSettings._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$UserSettingsToJson(UserSettings instance) =>
    <String, dynamic>{
      'notifications': instance.notifications.toJson(),
      'theme': ?UserSettings._write_theme(instance.theme),
    };

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rt_notification_created.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RtNotificationCreated _$RtNotificationCreatedFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['notification', 'unreadCount'],
    disallowNullValues: const ['notification', 'unreadCount'],
  );
  return RtNotificationCreated(
    notification: Notification.fromJson(
      json['notification'] as Map<String, dynamic>,
    ),
    unreadCount: RtNotificationCreated._read_unreadCount(json['unreadCount']),
    additionalProperties:
        RtNotificationCreated._extras(json, 'additionalProperties') == null
        ? const {}
        : RtNotificationCreated._readExtras(
            RtNotificationCreated._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RtNotificationCreatedToJson(
  RtNotificationCreated instance,
) => <String, dynamic>{
  'notification': instance.notification.toJson(),
  'unreadCount': ?RtNotificationCreated._write_unreadCount(
    instance.unreadCount,
  ),
};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_page.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationPage _$NotificationPageFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['items', 'nextBefore', 'unreadCount'],
    disallowNullValues: const ['items', 'unreadCount'],
  );
  return NotificationPage(
    items: (json['items'] as List<dynamic>)
        .map((e) => Notification.fromJson(e as Map<String, dynamic>))
        .toList(),
    nextBefore: NotificationPage._read_nextBefore(json['nextBefore']),
    unreadCount: NotificationPage._read_unreadCount(json['unreadCount']),
    additionalProperties:
        NotificationPage._extras(json, 'additionalProperties') == null
        ? const {}
        : NotificationPage._readExtras(
            NotificationPage._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$NotificationPageToJson(NotificationPage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'nextBefore': NotificationPage._write_nextBefore(instance.nextBefore),
      'unreadCount': ?NotificationPage._write_unreadCount(instance.unreadCount),
    };

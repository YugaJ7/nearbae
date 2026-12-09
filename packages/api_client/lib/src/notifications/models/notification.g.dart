// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Notification _$NotificationFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'type',
      'category',
      'title',
      'body',
      'data',
      'createdAt',
    ],
    disallowNullValues: const [
      'type',
      'category',
      'title',
      'body',
      'data',
      'createdAt',
    ],
  );
  return Notification(
    id: Notification._read_id(json['id']),
    type: Notification._read_type(json['type']),
    category: Notification._read_category(json['category']),
    title: json['title'] as String,
    body: json['body'] as String,
    data: NotificationData.fromJson(json['data'] as Map<String, dynamic>),
    readAt: Notification._read_readAt(json['readAt']),
    createdAt: Notification._read_createdAt(json['createdAt']),
    additionalProperties:
        Notification._extras(json, 'additionalProperties') == null
        ? const {}
        : Notification._readExtras(
            Notification._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$NotificationToJson(Notification instance) =>
    <String, dynamic>{
      'id': Notification._write_id(instance.id),
      'type': ?Notification._write_type(instance.type),
      'category': ?Notification._write_category(instance.category),
      'title': instance.title,
      'body': instance.body,
      'data': instance.data.toJson(),
      'readAt': ?Notification._write_readAt(instance.readAt),
      'createdAt': ?Notification._write_createdAt(instance.createdAt),
    };

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NotificationSettings _$NotificationSettingsFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'nearby_orders',
      'requests',
      'order_updates',
      'order_runs',
      'messages',
    ],
    disallowNullValues: const [
      'nearby_orders',
      'requests',
      'order_updates',
      'order_runs',
      'messages',
    ],
  );
  return NotificationSettings(
    nearbyOrders: json['nearby_orders'] as bool,
    requests: json['requests'] as bool,
    orderUpdates: json['order_updates'] as bool,
    orderRuns: json['order_runs'] as bool,
    messages: json['messages'] as bool,
    additionalProperties:
        NotificationSettings._extras(json, 'additionalProperties') == null
        ? const {}
        : NotificationSettings._readExtras(
            NotificationSettings._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$NotificationSettingsToJson(
  NotificationSettings instance,
) => <String, dynamic>{
  'nearby_orders': instance.nearbyOrders,
  'requests': instance.requests,
  'order_updates': instance.orderUpdates,
  'order_runs': instance.orderRuns,
  'messages': instance.messages,
};

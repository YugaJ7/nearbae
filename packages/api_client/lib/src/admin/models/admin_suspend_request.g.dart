// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_suspend_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminSuspendRequest _$AdminSuspendRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['reason'],
    requiredKeys: const ['reason'],
    disallowNullValues: const ['reason'],
  );
  return AdminSuspendRequest(reason: json['reason'] as String);
}

Map<String, dynamic> _$AdminSuspendRequestToJson(
  AdminSuspendRequest instance,
) => <String, dynamic>{'reason': instance.reason};

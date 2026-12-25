// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_delete_user_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminDeleteUserRequest _$AdminDeleteUserRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['email'],
    requiredKeys: const ['email'],
    disallowNullValues: const ['email'],
  );
  return AdminDeleteUserRequest(email: json['email'] as String);
}

Map<String, dynamic> _$AdminDeleteUserRequestToJson(
  AdminDeleteUserRequest instance,
) => <String, dynamic>{'email': instance.email};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'update_me_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UpdateMeRequest _$UpdateMeRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['name', 'avatar', 'gender', 'upiId'],
    disallowNullValues: const ['name', 'avatar', 'gender'],
  );
  return UpdateMeRequest(
    name: json['name'] as String?,
    avatar: json['avatar'] == null
        ? null
        : Avatar.fromJson(json['avatar'] as Map<String, dynamic>),
    gender: UpdateMeRequest._read_gender(json['gender']),
    upiId: json['upiId'] as String?,
  );
}

Map<String, dynamic> _$UpdateMeRequestToJson(UpdateMeRequest instance) =>
    <String, dynamic>{
      'name': ?instance.name,
      'avatar': ?instance.avatar?.toJson(),
      'gender': ?UpdateMeRequest._write_gender(instance.gender),
      'upiId': ?instance.upiId,
    };

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Me _$MeFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'email',
      'emailDomain',
      'avatar',
      'stats',
      'settings',
      'status',
      'verified',
    ],
    disallowNullValues: const [
      'email',
      'emailDomain',
      'avatar',
      'stats',
      'settings',
      'status',
      'verified',
      'createdAt',
    ],
  );
  return Me(
    id: Me._read_id(json['id']),
    email: json['email'] as String,
    emailDomain: json['emailDomain'] as String,
    name: json['name'] as String?,
    gender: Me._read_gender(json['gender']),
    avatar: Avatar.fromJson(json['avatar'] as Map<String, dynamic>),
    upiId: json['upiId'] as String?,
    stats: UserStats.fromJson(json['stats'] as Map<String, dynamic>),
    settings: UserSettings.fromJson(json['settings'] as Map<String, dynamic>),
    legal: json['legal'] == null
        ? null
        : LegalState.fromJson(json['legal'] as Map<String, dynamic>),
    status: Me._read_status(json['status']),
    verified: json['verified'] as bool,
    activeGroupId: !json.containsKey('activeGroupId')
        ? null
        : Me._read_activeGroupId(json['activeGroupId']),
    activeIntentId: !json.containsKey('activeIntentId')
        ? null
        : Me._read_activeIntentId(json['activeIntentId']),
    createdAt: Me._read_createdAt(json['createdAt']),
    additionalProperties: Me._extras(json, 'additionalProperties') == null
        ? const {}
        : Me._readExtras(Me._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$MeToJson(Me instance) => <String, dynamic>{
  'id': Me._write_id(instance.id),
  'email': instance.email,
  'emailDomain': instance.emailDomain,
  'name': ?instance.name,
  'gender': ?Me._write_gender(instance.gender),
  'avatar': instance.avatar.toJson(),
  'upiId': ?instance.upiId,
  'stats': instance.stats.toJson(),
  'settings': instance.settings.toJson(),
  'legal': ?instance.legal?.toJson(),
  'status': ?Me._write_status(instance.status),
  'verified': instance.verified,
  if (instance.activeGroupId case final $value?)
    'activeGroupId': Me._write_activeGroupId($value),
  if (instance.activeIntentId case final $value?)
    'activeIntentId': Me._write_activeIntentId($value),
  'createdAt': ?Me._write_createdAt(instance.createdAt),
};

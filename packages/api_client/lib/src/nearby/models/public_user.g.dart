// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicUser _$PublicUserFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'name',
      'avatar',
      'ratingUp',
      'ratingDown',
      'verifiedCircleName',
    ],
    disallowNullValues: const ['name', 'avatar', 'ratingUp', 'ratingDown'],
  );
  return PublicUser(
    id: PublicUser._read_id(json['id']),
    name: json['name'] as String,
    avatar: Avatar.fromJson(json['avatar'] as Map<String, dynamic>),
    ratingUp: PublicUser._read_ratingUp(json['ratingUp']),
    ratingDown: PublicUser._read_ratingDown(json['ratingDown']),
    verifiedCircleName: json['verifiedCircleName'] as String?,
    additionalProperties:
        PublicUser._extras(json, 'additionalProperties') == null
        ? const {}
        : PublicUser._readExtras(
            PublicUser._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$PublicUserToJson(PublicUser instance) =>
    <String, dynamic>{
      'id': PublicUser._write_id(instance.id),
      'name': instance.name,
      'avatar': instance.avatar.toJson(),
      'ratingUp': ?PublicUser._write_ratingUp(instance.ratingUp),
      'ratingDown': ?PublicUser._write_ratingDown(instance.ratingDown),
      'verifiedCircleName': instance.verifiedCircleName,
    };

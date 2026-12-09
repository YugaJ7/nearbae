// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_circle_update.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminCircleUpdate _$AdminCircleUpdateFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['emailDomains'],
    requiredKeys: const ['emailDomains'],
    disallowNullValues: const ['emailDomains'],
  );
  return AdminCircleUpdate(
    emailDomains: (json['emailDomains'] as List<dynamic>)
        .map((e) => e as String)
        .toList(),
  );
}

Map<String, dynamic> _$AdminCircleUpdateToJson(AdminCircleUpdate instance) =>
    <String, dynamic>{'emailDomains': instance.emailDomains};

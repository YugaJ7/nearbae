// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invite_link.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InviteLink _$InviteLinkFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['code', 'url'],
    disallowNullValues: const ['url'],
  );
  return InviteLink(
    code: InviteLink._read_code(json['code']),
    url: json['url'] as String,
    additionalProperties:
        InviteLink._extras(json, 'additionalProperties') == null
        ? const {}
        : InviteLink._readExtras(
            InviteLink._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$InviteLinkToJson(InviteLink instance) =>
    <String, dynamic>{
      'code': InviteLink._write_code(instance.code),
      'url': instance.url,
    };

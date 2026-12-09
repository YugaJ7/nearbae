// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'request_accepted.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RequestAccepted _$RequestAcceptedFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['request', 'group'],
    disallowNullValues: const ['request', 'group'],
  );
  return RequestAccepted(
    request: Request.fromJson(json['request'] as Map<String, dynamic>),
    group: Group.fromJson(json['group'] as Map<String, dynamic>),
    additionalProperties:
        RequestAccepted._extras(json, 'additionalProperties') == null
        ? const {}
        : RequestAccepted._readExtras(
            RequestAccepted._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RequestAcceptedToJson(RequestAccepted instance) =>
    <String, dynamic>{
      'request': instance.request.toJson(),
      'group': instance.group.toJson(),
    };

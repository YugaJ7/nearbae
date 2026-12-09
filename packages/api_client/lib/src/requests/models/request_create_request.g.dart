// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'request_create_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RequestCreateRequest _$RequestCreateRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['toIntentId'],
    requiredKeys: const ['toIntentId'],
  );
  return RequestCreateRequest(
    toIntentId: RequestCreateRequest._read_toIntentId(json['toIntentId']),
  );
}

Map<String, dynamic> _$RequestCreateRequestToJson(
  RequestCreateRequest instance,
) => <String, dynamic>{
  'toIntentId': RequestCreateRequest._write_toIntentId(instance.toIntentId),
};

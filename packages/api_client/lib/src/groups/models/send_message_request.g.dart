// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'send_message_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SendMessageRequest _$SendMessageRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['clientMessageId', 'body'],
    requiredKeys: const ['clientMessageId', 'body'],
    disallowNullValues: const ['clientMessageId', 'body'],
  );
  return SendMessageRequest(
    clientMessageId: json['clientMessageId'] as String,
    body: json['body'] as String,
  );
}

Map<String, dynamic> _$SendMessageRequestToJson(SendMessageRequest instance) =>
    <String, dynamic>{
      'clientMessageId': instance.clientMessageId,
      'body': instance.body,
    };

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Message _$MessageFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'groupId',
      'clientMessageId',
      'type',
      'createdAt',
    ],
    disallowNullValues: const ['clientMessageId', 'type', 'createdAt'],
  );
  return Message(
    id: Message._read_id(json['id']),
    groupId: Message._read_groupId(json['groupId']),
    senderId: !json.containsKey('senderId')
        ? null
        : Message._read_senderId(json['senderId']),
    clientMessageId: json['clientMessageId'] as String,
    type: Message._read_type(json['type']),
    body: json['body'] as String?,
    systemCode: json['systemCode'] as String?,
    params: json['params'] as Map<String, dynamic>?,
    createdAt: Message._read_createdAt(json['createdAt']),
    additionalProperties: Message._extras(json, 'additionalProperties') == null
        ? const {}
        : Message._readExtras(Message._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$MessageToJson(Message instance) => <String, dynamic>{
  'id': Message._write_id(instance.id),
  'groupId': Message._write_groupId(instance.groupId),
  if (instance.senderId case final $value?)
    'senderId': Message._write_senderId($value),
  'clientMessageId': instance.clientMessageId,
  'type': ?Message._write_type(instance.type),
  'body': ?instance.body,
  'systemCode': ?instance.systemCode,
  'params': ?instance.params,
  'createdAt': ?Message._write_createdAt(instance.createdAt),
};

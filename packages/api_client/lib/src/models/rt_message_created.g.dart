// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rt_message_created.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RtMessageCreated _$RtMessageCreatedFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['message'],
    disallowNullValues: const ['message'],
  );
  return RtMessageCreated(
    message: Message.fromJson(json['message'] as Map<String, dynamic>),
    additionalProperties:
        RtMessageCreated._extras(json, 'additionalProperties') == null
        ? const {}
        : RtMessageCreated._readExtras(
            RtMessageCreated._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RtMessageCreatedToJson(RtMessageCreated instance) =>
    <String, dynamic>{'message': instance.message.toJson()};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'message_page.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MessagePage _$MessagePageFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['items', 'nextBefore'],
    disallowNullValues: const ['items'],
  );
  return MessagePage(
    items: (json['items'] as List<dynamic>)
        .map((e) => Message.fromJson(e as Map<String, dynamic>))
        .toList(),
    nextBefore: MessagePage._read_nextBefore(json['nextBefore']),
    additionalProperties:
        MessagePage._extras(json, 'additionalProperties') == null
        ? const {}
        : MessagePage._readExtras(
            MessagePage._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$MessagePageToJson(MessagePage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'nextBefore': MessagePage._write_nextBefore(instance.nextBefore),
    };

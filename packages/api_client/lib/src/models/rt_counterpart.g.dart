// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rt_counterpart.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RtCounterpart _$RtCounterpartFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'name'],
    disallowNullValues: const ['name'],
  );
  return RtCounterpart(
    id: RtCounterpart._read_id(json['id']),
    name: json['name'] as String,
    additionalProperties:
        RtCounterpart._extras(json, 'additionalProperties') == null
        ? const {}
        : RtCounterpart._readExtras(
            RtCounterpart._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RtCounterpartToJson(RtCounterpart instance) =>
    <String, dynamic>{
      'id': RtCounterpart._write_id(instance.id),
      'name': instance.name,
    };

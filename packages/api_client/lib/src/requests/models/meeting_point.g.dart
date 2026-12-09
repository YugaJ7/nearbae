// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'meeting_point.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeetingPoint _$MeetingPointFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['label', 'note'],
    disallowNullValues: const ['label', 'setAt'],
  );
  return MeetingPoint(
    label: json['label'] as String,
    note: json['note'] as String?,
    setBy: !json.containsKey('setBy')
        ? null
        : MeetingPoint._read_setBy(json['setBy']),
    setAt: MeetingPoint._read_setAt(json['setAt']),
    additionalProperties:
        MeetingPoint._extras(json, 'additionalProperties') == null
        ? const {}
        : MeetingPoint._readExtras(
            MeetingPoint._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$MeetingPointToJson(MeetingPoint instance) =>
    <String, dynamic>{
      'label': instance.label,
      'note': instance.note,
      if (instance.setBy case final $value?)
        'setBy': MeetingPoint._write_setBy($value),
      'setAt': ?MeetingPoint._write_setAt(instance.setAt),
    };

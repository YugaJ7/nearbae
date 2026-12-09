// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rt_nearby_changed.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RtNearbyChanged _$RtNearbyChangedFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['op'],
    disallowNullValues: const ['op', 'person'],
  );
  return RtNearbyChanged(
    op: RtNearbyChanged._read_op(json['op']),
    intentId: !json.containsKey('intentId')
        ? null
        : RtNearbyChanged._read_intentId(json['intentId']),
    person: json['person'] == null
        ? null
        : NearbyPerson.fromJson(json['person'] as Map<String, dynamic>),
    additionalProperties:
        RtNearbyChanged._extras(json, 'additionalProperties') == null
        ? const {}
        : RtNearbyChanged._readExtras(
            RtNearbyChanged._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RtNearbyChangedToJson(RtNearbyChanged instance) =>
    <String, dynamic>{
      'op': ?RtNearbyChanged._write_op(instance.op),
      if (instance.intentId case final $value?)
        'intentId': RtNearbyChanged._write_intentId($value),
      'person': ?instance.person?.toJson(),
    };

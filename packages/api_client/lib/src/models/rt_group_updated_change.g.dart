// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rt_group_updated_change.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RtGroupUpdatedChange _$RtGroupUpdatedChangeFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['kind', 'actorId', 'subjectUserId'],
    disallowNullValues: const ['kind'],
  );
  return RtGroupUpdatedChange(
    kind: RtGroupUpdatedChange._read_kind(json['kind']),
    actorId: RtGroupUpdatedChange._read_actorId(json['actorId']),
    subjectUserId: RtGroupUpdatedChange._read_subjectUserId(
      json['subjectUserId'],
    ),
    additionalProperties:
        RtGroupUpdatedChange._extras(json, 'additionalProperties') == null
        ? const {}
        : RtGroupUpdatedChange._readExtras(
            RtGroupUpdatedChange._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RtGroupUpdatedChangeToJson(
  RtGroupUpdatedChange instance,
) => <String, dynamic>{
  'kind': ?RtGroupUpdatedChange._write_kind(instance.kind),
  'actorId': RtGroupUpdatedChange._write_actorId(instance.actorId),
  'subjectUserId': RtGroupUpdatedChange._write_subjectUserId(
    instance.subjectUserId,
  ),
};

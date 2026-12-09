// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rt_group_updated.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RtGroupUpdated _$RtGroupUpdatedFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['groupId', 'version', 'change', 'group'],
    disallowNullValues: const ['version', 'change', 'group'],
  );
  return RtGroupUpdated(
    groupId: RtGroupUpdated._read_groupId(json['groupId']),
    version: RtGroupUpdated._read_version(json['version']),
    change: RtGroupUpdatedChange.fromJson(
      json['change'] as Map<String, dynamic>,
    ),
    group: Group.fromJson(json['group'] as Map<String, dynamic>),
    additionalProperties:
        RtGroupUpdated._extras(json, 'additionalProperties') == null
        ? const {}
        : RtGroupUpdated._readExtras(
            RtGroupUpdated._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RtGroupUpdatedToJson(RtGroupUpdated instance) =>
    <String, dynamic>{
      'groupId': RtGroupUpdated._write_groupId(instance.groupId),
      'version': ?RtGroupUpdated._write_version(instance.version),
      'change': instance.change.toJson(),
      'group': instance.group.toJson(),
    };

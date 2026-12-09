// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'run_circle.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RunCircle _$RunCircleFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'name'],
    disallowNullValues: const ['name'],
  );
  return RunCircle(
    id: RunCircle._read_id(json['id']),
    name: json['name'] as String,
    additionalProperties:
        RunCircle._extras(json, 'additionalProperties') == null
        ? const {}
        : RunCircle._readExtras(
            RunCircle._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RunCircleToJson(RunCircle instance) => <String, dynamic>{
  'id': RunCircle._write_id(instance.id),
  'name': instance.name,
};

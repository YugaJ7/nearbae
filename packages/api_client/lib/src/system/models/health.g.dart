// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'health.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Health _$HealthFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['status', 'version', 'uptimeS', 'db'],
    disallowNullValues: const ['status', 'version', 'uptimeS', 'db'],
  );
  return Health(
    status: Health._read_status(json['status']),
    version: json['version'] as String,
    uptimeS: Health._read_uptimeS(json['uptimeS']),
    db: Health._read_db(json['db']),
    additionalProperties: Health._extras(json, 'additionalProperties') == null
        ? const {}
        : Health._readExtras(Health._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$HealthToJson(Health instance) => <String, dynamic>{
  'status': ?Health._write_status(instance.status),
  'version': instance.version,
  'uptimeS': ?Health._write_uptimeS(instance.uptimeS),
  'db': ?Health._write_db(instance.db),
};

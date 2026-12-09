// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'error_body.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ErrorBody _$ErrorBodyFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['code', 'message'],
    disallowNullValues: const ['code', 'message', 'details'],
  );
  return ErrorBody(
    code: ErrorBody._read_code(json['code']),
    message: json['message'] as String,
    details: json['details'] as Map<String, dynamic>?,
    additionalProperties:
        ErrorBody._extras(json, 'additionalProperties') == null
        ? const {}
        : ErrorBody._readExtras(
            ErrorBody._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ErrorBodyToJson(ErrorBody instance) => <String, dynamic>{
  'code': ?ErrorBody._write_code(instance.code),
  'message': instance.message,
  'details': ?instance.details,
};

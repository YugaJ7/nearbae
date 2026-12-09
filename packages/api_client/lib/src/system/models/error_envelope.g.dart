// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'error_envelope.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ErrorEnvelope _$ErrorEnvelopeFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['error'],
    disallowNullValues: const ['error'],
  );
  return ErrorEnvelope(
    error: ErrorBody.fromJson(json['error'] as Map<String, dynamic>),
    additionalProperties:
        ErrorEnvelope._extras(json, 'additionalProperties') == null
        ? const {}
        : ErrorEnvelope._readExtras(
            ErrorEnvelope._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$ErrorEnvelopeToJson(ErrorEnvelope instance) =>
    <String, dynamic>{'error': instance.error.toJson()};

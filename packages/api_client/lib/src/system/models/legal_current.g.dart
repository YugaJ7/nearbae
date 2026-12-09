// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'legal_current.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LegalCurrent _$LegalCurrentFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'termsVersion',
      'privacyVersion',
      'termsUrl',
      'privacyUrl',
      'deleteAccountUrl',
    ],
    disallowNullValues: const [
      'termsVersion',
      'privacyVersion',
      'termsUrl',
      'privacyUrl',
      'deleteAccountUrl',
    ],
  );
  return LegalCurrent(
    termsVersion: json['termsVersion'] as String,
    privacyVersion: json['privacyVersion'] as String,
    termsUrl: json['termsUrl'] as String,
    privacyUrl: json['privacyUrl'] as String,
    deleteAccountUrl: json['deleteAccountUrl'] as String,
    additionalProperties:
        LegalCurrent._extras(json, 'additionalProperties') == null
        ? const {}
        : LegalCurrent._readExtras(
            LegalCurrent._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$LegalCurrentToJson(LegalCurrent instance) =>
    <String, dynamic>{
      'termsVersion': instance.termsVersion,
      'privacyVersion': instance.privacyVersion,
      'termsUrl': instance.termsUrl,
      'privacyUrl': instance.privacyUrl,
      'deleteAccountUrl': instance.deleteAccountUrl,
    };

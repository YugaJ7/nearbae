// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'legal_acceptance_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LegalAcceptanceRequest _$LegalAcceptanceRequestFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['termsVersion', 'privacyVersion', 'ageConfirmed'],
    requiredKeys: const ['termsVersion', 'privacyVersion', 'ageConfirmed'],
    disallowNullValues: const [
      'termsVersion',
      'privacyVersion',
      'ageConfirmed',
    ],
  );
  return LegalAcceptanceRequest(
    termsVersion: json['termsVersion'] as String,
    privacyVersion: json['privacyVersion'] as String,
    ageConfirmed: LegalAcceptanceRequest._read_ageConfirmed(
      json['ageConfirmed'],
    ),
  );
}

Map<String, dynamic> _$LegalAcceptanceRequestToJson(
  LegalAcceptanceRequest instance,
) => <String, dynamic>{
  'termsVersion': instance.termsVersion,
  'privacyVersion': instance.privacyVersion,
  'ageConfirmed': ?LegalAcceptanceRequest._write_ageConfirmed(
    instance.ageConfirmed,
  ),
};

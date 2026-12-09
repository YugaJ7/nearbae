// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'legal_state.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LegalState _$LegalStateFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    disallowNullValues: const [
      'termsVersion',
      'privacyVersion',
      'acceptedAt',
      'ageConfirmedAt',
    ],
  );
  return LegalState(
    termsVersion: json['termsVersion'] as String?,
    privacyVersion: json['privacyVersion'] as String?,
    acceptedAt: LegalState._read_acceptedAt(json['acceptedAt']),
    ageConfirmedAt: LegalState._read_ageConfirmedAt(json['ageConfirmedAt']),
    additionalProperties:
        LegalState._extras(json, 'additionalProperties') == null
        ? const {}
        : LegalState._readExtras(
            LegalState._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$LegalStateToJson(
  LegalState instance,
) => <String, dynamic>{
  'termsVersion': ?instance.termsVersion,
  'privacyVersion': ?instance.privacyVersion,
  'acceptedAt': ?LegalState._write_acceptedAt(instance.acceptedAt),
  'ageConfirmedAt': ?LegalState._write_ageConfirmedAt(instance.ageConfirmedAt),
};

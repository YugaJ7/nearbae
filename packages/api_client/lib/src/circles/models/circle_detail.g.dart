// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'circle_detail.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CircleDetail _$CircleDetailFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'name',
      'type',
      'city',
      'womenOnly',
      'memberCount',
      'isMember',
      'myRole',
      'verifiedBy',
    ],
    disallowNullValues: const [
      'name',
      'type',
      'city',
      'womenOnly',
      'memberCount',
      'joinByEmail',
      'isMember',
      'myRole',
      'verifiedBy',
      'emailDomains',
    ],
  );
  return CircleDetail(
    id: CircleDetail._read_id(json['id']),
    name: json['name'] as String,
    type: CircleDetail._read_type(json['type']),
    city: json['city'] as String,
    landmark: json['landmark'] as String?,
    womenOnly: json['womenOnly'] as bool,
    memberCount: CircleDetail._read_memberCount(json['memberCount']),
    approxDistanceM: CircleDetail._read_approxDistanceM(
      json['approxDistanceM'],
    ),
    joinByEmail: json['joinByEmail'] as bool?,
    isMember: json['isMember'] as bool,
    myRole: CircleDetail._read_myRole(json['myRole']),
    verifiedBy: CircleDetail._read_verifiedBy(json['verifiedBy']),
    inviteCode: !json.containsKey('inviteCode')
        ? null
        : CircleDetail._read_inviteCode(json['inviteCode']),
    emailDomains: (json['emailDomains'] as List<dynamic>?)
        ?.map((e) => e as String)
        .toList(),
    additionalProperties:
        CircleDetail._extras(json, 'additionalProperties') == null
        ? const {}
        : CircleDetail._readExtras(
            CircleDetail._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$CircleDetailToJson(CircleDetail instance) =>
    <String, dynamic>{
      'id': CircleDetail._write_id(instance.id),
      'name': instance.name,
      'type': ?CircleDetail._write_type(instance.type),
      'city': instance.city,
      'landmark': ?instance.landmark,
      'womenOnly': instance.womenOnly,
      'memberCount': ?CircleDetail._write_memberCount(instance.memberCount),
      'approxDistanceM': ?CircleDetail._write_approxDistanceM(
        instance.approxDistanceM,
      ),
      'joinByEmail': ?instance.joinByEmail,
      'isMember': instance.isMember,
      'myRole': ?CircleDetail._write_myRole(instance.myRole),
      'verifiedBy': ?CircleDetail._write_verifiedBy(instance.verifiedBy),
      if (instance.inviteCode case final $value?)
        'inviteCode': CircleDetail._write_inviteCode($value),
      'emailDomains': ?instance.emailDomains,
    };

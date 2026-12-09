// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionResponse _$SessionResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['user', 'needsOnboarding', 'isNewUser'],
    disallowNullValues: const [
      'user',
      'needsOnboarding',
      'isNewUser',
      'autoJoinedCircleIds',
    ],
  );
  return SessionResponse(
    user: Me.fromJson(json['user'] as Map<String, dynamic>),
    needsOnboarding: OnboardingFlags.fromJson(
      json['needsOnboarding'] as Map<String, dynamic>,
    ),
    isNewUser: json['isNewUser'] as bool,
    autoJoinedCircleIds: SessionResponse._read_autoJoinedCircleIds(
      json['autoJoinedCircleIds'],
    ),
    additionalProperties:
        SessionResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : SessionResponse._readExtras(
            SessionResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$SessionResponseToJson(SessionResponse instance) =>
    <String, dynamic>{
      'user': instance.user.toJson(),
      'needsOnboarding': instance.needsOnboarding.toJson(),
      'isNewUser': instance.isNewUser,
      'autoJoinedCircleIds': ?SessionResponse._write_autoJoinedCircleIds(
        instance.autoJoinedCircleIds,
      ),
    };

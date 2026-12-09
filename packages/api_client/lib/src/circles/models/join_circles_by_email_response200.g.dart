// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'join_circles_by_email_response200.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

JoinCirclesByEmailResponse200 _$JoinCirclesByEmailResponse200FromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['joined'],
    disallowNullValues: const ['joined'],
  );
  return JoinCirclesByEmailResponse200(
    joined: (json['joined'] as List<dynamic>)
        .map((e) => CircleDetail.fromJson(e as Map<String, dynamic>))
        .toList(),
    additionalProperties:
        JoinCirclesByEmailResponse200._extras(json, 'additionalProperties') ==
            null
        ? const {}
        : JoinCirclesByEmailResponse200._readExtras(
            JoinCirclesByEmailResponse200._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$JoinCirclesByEmailResponse200ToJson(
  JoinCirclesByEmailResponse200 instance,
) => <String, dynamic>{
  'joined': instance.joined.map((e) => e.toJson()).toList(),
};

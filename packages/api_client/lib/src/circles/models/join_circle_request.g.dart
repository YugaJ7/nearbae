// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'join_circle_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

JoinCircleRequest _$JoinCircleRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(json, requiredKeys: const ['code']);
  return JoinCircleRequest(
    code: JoinCircleRequest._read_code(json['code']),
    additionalProperties:
        JoinCircleRequest._extras(json, 'additionalProperties') == null
        ? const {}
        : JoinCircleRequest._readExtras(
            JoinCircleRequest._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$JoinCircleRequestToJson(JoinCircleRequest instance) =>
    <String, dynamic>{'code': JoinCircleRequest._write_code(instance.code)};

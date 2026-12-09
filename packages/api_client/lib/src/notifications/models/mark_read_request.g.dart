// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mark_read_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MarkReadRequest _$MarkReadRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['ids', 'all'],
    disallowNullValues: const ['ids', 'all'],
  );
  return MarkReadRequest(
    ids: MarkReadRequest._read_ids(json['ids']),
    all: json['all'] as bool?,
  );
}

Map<String, dynamic> _$MarkReadRequestToJson(MarkReadRequest instance) =>
    <String, dynamic>{
      'ids': ?MarkReadRequest._write_ids(instance.ids),
      'all': ?instance.all,
    };

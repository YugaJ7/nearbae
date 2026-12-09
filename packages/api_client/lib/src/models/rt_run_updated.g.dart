// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rt_run_updated.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RtRunUpdated _$RtRunUpdatedFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['op', 'run'],
    disallowNullValues: const ['op', 'run', 'notEligibleReason'],
  );
  return RtRunUpdated(
    op: RtRunUpdated._read_op(json['op']),
    run: RtRunSummary.fromJson(json['run'] as Map<String, dynamic>),
    notEligibleReason: RtRunUpdated._read_notEligibleReason(
      json['notEligibleReason'],
    ),
    additionalProperties:
        RtRunUpdated._extras(json, 'additionalProperties') == null
        ? const {}
        : RtRunUpdated._readExtras(
            RtRunUpdated._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$RtRunUpdatedToJson(RtRunUpdated instance) =>
    <String, dynamic>{
      'op': ?RtRunUpdated._write_op(instance.op),
      'run': instance.run.toJson(),
      'notEligibleReason': ?RtRunUpdated._write_notEligibleReason(
        instance.notEligibleReason,
      ),
    };

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'group.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Group _$GroupFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'version',
      'origin',
      'platform',
      'status',
      'closeReason',
      'hostId',
      'hostUpiId',
      'members',
      'meetingPoint',
      'cartValueInr',
      'remainingGapInr',
      'hostNeededSince',
      'orderPlacedAt',
      'closedAt',
    ],
    disallowNullValues: const [
      'version',
      'origin',
      'platform',
      'status',
      'members',
      'createdAt',
    ],
  );
  return Group(
    id: Group._read_id(json['id']),
    version: Group._read_version(json['version']),
    origin: Group._read_origin(json['origin']),
    runId: !json.containsKey('runId') ? null : Group._read_runId(json['runId']),
    platform: Group._read_platform(json['platform']),
    status: Group._read_status(json['status']),
    closeReason: Group._read_closeReason(json['closeReason']),
    hostId: Group._read_hostId(json['hostId']),
    hostUpiId: json['hostUpiId'] as String?,
    members: (json['members'] as List<dynamic>)
        .map((e) => GroupMember.fromJson(e as Map<String, dynamic>))
        .toList(),
    meetingPoint: json['meetingPoint'] == null
        ? null
        : MeetingPoint.fromJson(json['meetingPoint'] as Map<String, dynamic>),
    freeDeliveryThresholdInr: Group._read_freeDeliveryThresholdInr(
      json['freeDeliveryThresholdInr'],
    ),
    cartValueInr: Group._read_cartValueInr(json['cartValueInr']),
    remainingGapInr: Group._read_remainingGapInr(json['remainingGapInr']),
    totalInr: !json.containsKey('totalInr')
        ? null
        : Group._read_totalInr(json['totalInr']),
    hostNeededSince: Group._read_hostNeededSince(json['hostNeededSince']),
    orderPlacedAt: Group._read_orderPlacedAt(json['orderPlacedAt']),
    closedAt: Group._read_closedAt(json['closedAt']),
    createdAt: Group._read_createdAt(json['createdAt']),
    additionalProperties: Group._extras(json, 'additionalProperties') == null
        ? const {}
        : Group._readExtras(Group._extras(json, 'additionalProperties')),
  );
}

Map<String, dynamic> _$GroupToJson(Group instance) => <String, dynamic>{
  'id': Group._write_id(instance.id),
  'version': ?Group._write_version(instance.version),
  'origin': ?Group._write_origin(instance.origin),
  if (instance.runId case final $value?) 'runId': Group._write_runId($value),
  'platform': ?Group._write_platform(instance.platform),
  'status': ?Group._write_status(instance.status),
  'closeReason': Group._write_closeReason(instance.closeReason),
  'hostId': Group._write_hostId(instance.hostId),
  'hostUpiId': instance.hostUpiId,
  'members': instance.members.map((e) => e.toJson()).toList(),
  'meetingPoint': instance.meetingPoint?.toJson(),
  'freeDeliveryThresholdInr': ?Group._write_freeDeliveryThresholdInr(
    instance.freeDeliveryThresholdInr,
  ),
  'cartValueInr': Group._write_cartValueInr(instance.cartValueInr),
  'remainingGapInr': Group._write_remainingGapInr(instance.remainingGapInr),
  if (instance.totalInr case final $value?)
    'totalInr': Group._write_totalInr($value),
  'hostNeededSince': Group._write_hostNeededSince(instance.hostNeededSince),
  'orderPlacedAt': Group._write_orderPlacedAt(instance.orderPlacedAt),
  'closedAt': Group._write_closedAt(instance.closedAt),
  'createdAt': ?Group._write_createdAt(instance.createdAt),
};

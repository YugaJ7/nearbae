// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_stats.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserStats _$UserStatsFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const [
      'ratingUp',
      'ratingDown',
      'ordersPooled',
      'feesSavedInr',
    ],
    disallowNullValues: const ['ratingUp', 'ratingDown', 'ordersPooled'],
  );
  return UserStats(
    ratingUp: UserStats._read_ratingUp(json['ratingUp']),
    ratingDown: UserStats._read_ratingDown(json['ratingDown']),
    ordersPooled: UserStats._read_ordersPooled(json['ordersPooled']),
    feesSavedInr: UserStats._read_feesSavedInr(json['feesSavedInr']),
    additionalProperties:
        UserStats._extras(json, 'additionalProperties') == null
        ? const {}
        : UserStats._readExtras(
            UserStats._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$UserStatsToJson(UserStats instance) => <String, dynamic>{
  'ratingUp': ?UserStats._write_ratingUp(instance.ratingUp),
  'ratingDown': ?UserStats._write_ratingDown(instance.ratingDown),
  'ordersPooled': ?UserStats._write_ordersPooled(instance.ordersPooled),
  'feesSavedInr': UserStats._write_feesSavedInr(instance.feesSavedInr),
};

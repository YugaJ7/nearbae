// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dev_seed_request_auto_respond.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DevSeedRequestAutoRespond _$DevSeedRequestAutoRespondFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    allowedKeys: const ['enabled', 'minDelayS', 'maxDelayS', 'acceptRatio'],
    disallowNullValues: const [
      'enabled',
      'minDelayS',
      'maxDelayS',
      'acceptRatio',
    ],
  );
  return DevSeedRequestAutoRespond(
    enabled: DevSeedRequestAutoRespond._presentValue(json, 'enabled') == null
        ? true
        : DevSeedRequestAutoRespond._read_enabled(
            DevSeedRequestAutoRespond._presentValue(json, 'enabled') as Object,
          ),
    minDelayS:
        DevSeedRequestAutoRespond._presentValue(json, 'minDelayS') == null
        ? 5
        : DevSeedRequestAutoRespond._read_minDelayS(
            DevSeedRequestAutoRespond._presentValue(json, 'minDelayS')
                as Object,
          ),
    maxDelayS:
        DevSeedRequestAutoRespond._presentValue(json, 'maxDelayS') == null
        ? 40
        : DevSeedRequestAutoRespond._read_maxDelayS(
            DevSeedRequestAutoRespond._presentValue(json, 'maxDelayS')
                as Object,
          ),
    acceptRatio:
        DevSeedRequestAutoRespond._presentValue(json, 'acceptRatio') == null
        ? 0.5
        : DevSeedRequestAutoRespond._read_acceptRatio(
            DevSeedRequestAutoRespond._presentValue(json, 'acceptRatio')
                as Object,
          ),
  );
}

Map<String, dynamic> _$DevSeedRequestAutoRespondToJson(
  DevSeedRequestAutoRespond instance,
) => <String, dynamic>{
  'enabled': ?DevSeedRequestAutoRespond._write_enabled(instance.enabled),
  'minDelayS': ?DevSeedRequestAutoRespond._write_minDelayS(instance.minDelayS),
  'maxDelayS': ?DevSeedRequestAutoRespond._write_maxDelayS(instance.maxDelayS),
  'acceptRatio': ?DevSeedRequestAutoRespond._write_acceptRatio(
    instance.acceptRatio,
  ),
};

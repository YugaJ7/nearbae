// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'nearby_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

NearbyResponse _$NearbyResponseFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['myIntent', 'items', 'pendingOutgoing'],
    disallowNullValues: const ['myIntent', 'items', 'pendingOutgoing'],
  );
  return NearbyResponse(
    myIntent: Intent.fromJson(json['myIntent'] as Map<String, dynamic>),
    items: (json['items'] as List<dynamic>)
        .map((e) => NearbyPerson.fromJson(e as Map<String, dynamic>))
        .toList(),
    pendingOutgoing: NearbyResponse._read_pendingOutgoing(
      json['pendingOutgoing'],
    ),
    additionalProperties:
        NearbyResponse._extras(json, 'additionalProperties') == null
        ? const {}
        : NearbyResponse._readExtras(
            NearbyResponse._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$NearbyResponseToJson(NearbyResponse instance) =>
    <String, dynamic>{
      'myIntent': instance.myIntent.toJson(),
      'items': instance.items.map((e) => e.toJson()).toList(),
      'pendingOutgoing': ?NearbyResponse._write_pendingOutgoing(
        instance.pendingOutgoing,
      ),
    };

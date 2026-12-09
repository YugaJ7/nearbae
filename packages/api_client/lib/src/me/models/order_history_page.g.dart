// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_history_page.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderHistoryPage _$OrderHistoryPageFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['items', 'nextBefore', 'totals'],
    disallowNullValues: const ['items', 'totals'],
  );
  return OrderHistoryPage(
    items: (json['items'] as List<dynamic>)
        .map((e) => OrderHistoryItem.fromJson(e as Map<String, dynamic>))
        .toList(),
    nextBefore: OrderHistoryPage._read_nextBefore(json['nextBefore']),
    totals: OrderHistoryPageTotals.fromJson(
      json['totals'] as Map<String, dynamic>,
    ),
    additionalProperties:
        OrderHistoryPage._extras(json, 'additionalProperties') == null
        ? const {}
        : OrderHistoryPage._readExtras(
            OrderHistoryPage._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$OrderHistoryPageToJson(OrderHistoryPage instance) =>
    <String, dynamic>{
      'items': instance.items.map((e) => e.toJson()).toList(),
      'nextBefore': OrderHistoryPage._write_nextBefore(instance.nextBefore),
      'totals': instance.totals.toJson(),
    };

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_history_page_totals.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OrderHistoryPageTotals _$OrderHistoryPageTotalsFromJson(
  Map<String, dynamic> json,
) {
  $checkKeys(
    json,
    requiredKeys: const ['ordersPooled', 'feesSavedInr'],
    disallowNullValues: const ['ordersPooled'],
  );
  return OrderHistoryPageTotals(
    ordersPooled: OrderHistoryPageTotals._read_ordersPooled(
      json['ordersPooled'],
    ),
    feesSavedInr: OrderHistoryPageTotals._read_feesSavedInr(
      json['feesSavedInr'],
    ),
    additionalProperties:
        OrderHistoryPageTotals._extras(json, 'additionalProperties') == null
        ? const {}
        : OrderHistoryPageTotals._readExtras(
            OrderHistoryPageTotals._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$OrderHistoryPageTotalsToJson(
  OrderHistoryPageTotals instance,
) => <String, dynamic>{
  'ordersPooled': ?OrderHistoryPageTotals._write_ordersPooled(
    instance.ordersPooled,
  ),
  'feesSavedInr': OrderHistoryPageTotals._write_feesSavedInr(
    instance.feesSavedInr,
  ),
};

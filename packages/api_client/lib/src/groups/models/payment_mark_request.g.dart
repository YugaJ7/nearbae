// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'payment_mark_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PaymentMarkRequest _$PaymentMarkRequestFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    allowedKeys: const ['method', 'status'],
    requiredKeys: const ['method'],
    disallowNullValues: const ['method', 'status'],
  );
  return PaymentMarkRequest(
    method: PaymentMarkRequest._read_method(json['method']),
    status: PaymentMarkRequest._read_status(json['status']),
  );
}

Map<String, dynamic> _$PaymentMarkRequestToJson(PaymentMarkRequest instance) =>
    <String, dynamic>{
      'method': ?PaymentMarkRequest._write_method(instance.method),
      'status': ?PaymentMarkRequest._write_status(instance.status),
    };

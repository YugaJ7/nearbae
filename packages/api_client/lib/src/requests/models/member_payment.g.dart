// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member_payment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MemberPayment _$MemberPaymentFromJson(Map<String, dynamic> json) {
  $checkKeys(
    json,
    requiredKeys: const ['status'],
    disallowNullValues: const ['status'],
  );
  return MemberPayment(
    method: MemberPayment._read_method(json['method']),
    status: MemberPayment._read_status(json['status']),
    sentAt: MemberPayment._read_sentAt(json['sentAt']),
    confirmedAt: MemberPayment._read_confirmedAt(json['confirmedAt']),
    additionalProperties:
        MemberPayment._extras(json, 'additionalProperties') == null
        ? const {}
        : MemberPayment._readExtras(
            MemberPayment._extras(json, 'additionalProperties'),
          ),
  );
}

Map<String, dynamic> _$MemberPaymentToJson(MemberPayment instance) =>
    <String, dynamic>{
      'method': ?MemberPayment._write_method(instance.method),
      'status': ?MemberPayment._write_status(instance.status),
      'sentAt': ?MemberPayment._write_sentAt(instance.sentAt),
      'confirmedAt': ?MemberPayment._write_confirmedAt(instance.confirmedAt),
    };

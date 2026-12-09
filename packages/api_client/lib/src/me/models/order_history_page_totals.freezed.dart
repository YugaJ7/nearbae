// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order_history_page_totals.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OrderHistoryPageTotals {


/// Create a copy of OrderHistoryPageTotals
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderHistoryPageTotalsCopyWith<OrderHistoryPageTotals> get copyWith => _$OrderHistoryPageTotalsCopyWithImpl<OrderHistoryPageTotals>(this as OrderHistoryPageTotals, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OrderHistoryPageTotals;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderHistoryPageTotals&&(identical(other.ordersPooled, _this.ordersPooled) || other.ordersPooled == _this.ordersPooled)&&(identical(other.feesSavedInr, _this.feesSavedInr) || other.feesSavedInr == _this.feesSavedInr)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as OrderHistoryPageTotals;
  return Object.hash(runtimeType,_this.ordersPooled,_this.feesSavedInr,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as OrderHistoryPageTotals;
  return 'OrderHistoryPageTotals(ordersPooled: ${_this.ordersPooled}, feesSavedInr: ${_this.feesSavedInr}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $OrderHistoryPageTotalsCopyWith<$Res>  {
  factory $OrderHistoryPageTotalsCopyWith(OrderHistoryPageTotals value, $Res Function(OrderHistoryPageTotals) _then) = _$OrderHistoryPageTotalsCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, disallowNullValue: true, fromJson: OrderHistoryPageTotals._read_ordersPooled, toJson: OrderHistoryPageTotals._write_ordersPooled) int ordersPooled,@JsonKey(required: true, fromJson: OrderHistoryPageTotals._read_feesSavedInr, toJson: OrderHistoryPageTotals._write_feesSavedInr) Inr feesSavedInr,@JsonKey(readValue: OrderHistoryPageTotals._extras, fromJson: OrderHistoryPageTotals._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$InrCopyWith<$Res> get feesSavedInr;

}
/// @nodoc
class _$OrderHistoryPageTotalsCopyWithImpl<$Res>
    implements $OrderHistoryPageTotalsCopyWith<$Res> {
  _$OrderHistoryPageTotalsCopyWithImpl(this._self, this._then);

  final OrderHistoryPageTotals _self;
  final $Res Function(OrderHistoryPageTotals) _then;

/// Create a copy of OrderHistoryPageTotals
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ordersPooled = null,Object? feesSavedInr = null,Object? additionalProperties = null,}) {
  return _then(OrderHistoryPageTotals(
ordersPooled: null == ordersPooled ? _self.ordersPooled : ordersPooled // ignore: cast_nullable_to_non_nullable
as int,feesSavedInr: null == feesSavedInr ? _self.feesSavedInr : feesSavedInr // ignore: cast_nullable_to_non_nullable
as Inr,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of OrderHistoryPageTotals
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InrCopyWith<$Res> get feesSavedInr {
  
  return $InrCopyWith<$Res>(_self.feesSavedInr, (value) {
    return _then(_self.copyWith(feesSavedInr: value));
  });
}
}


/// Adds pattern-matching-related methods to [OrderHistoryPageTotals].
extension OrderHistoryPageTotalsPatterns on OrderHistoryPageTotals {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({required TResult orElse(),}){
final _that = this;
switch (_that) {
case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(){
final _that = this;
switch (_that) {
case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(){
final _that = this;
switch (_that) {
case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({required TResult orElse(),}) {final _that = this;
switch (_that) {
case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>() {final _that = this;
switch (_that) {
case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>() {final _that = this;
switch (_that) {
case _:
  return null;

}
}

}

// dart format on

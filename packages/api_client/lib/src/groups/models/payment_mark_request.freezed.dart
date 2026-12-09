// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'payment_mark_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PaymentMarkRequest {


/// Create a copy of PaymentMarkRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PaymentMarkRequestCopyWith<PaymentMarkRequest> get copyWith => _$PaymentMarkRequestCopyWithImpl<PaymentMarkRequest>(this as PaymentMarkRequest, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PaymentMarkRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PaymentMarkRequest&&(identical(other.method, _this.method) || other.method == _this.method)&&(identical(other.status, _this.status) || other.status == _this.status));
}


@override
int get hashCode {
  final _this = this as PaymentMarkRequest;
  return Object.hash(runtimeType,_this.method,_this.status);
}

@override
String toString() {
  final _this = this as PaymentMarkRequest;
  return 'PaymentMarkRequest(method: ${_this.method}, status: ${_this.status})';
}


}

/// @nodoc
abstract mixin class $PaymentMarkRequestCopyWith<$Res>  {
  factory $PaymentMarkRequestCopyWith(PaymentMarkRequest value, $Res Function(PaymentMarkRequest) _then) = _$PaymentMarkRequestCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, disallowNullValue: true, fromJson: PaymentMarkRequest._read_method, toJson: PaymentMarkRequest._write_method) PaymentMethod method,@JsonKey(disallowNullValue: true, includeIfNull: false, fromJson: PaymentMarkRequest._read_status, toJson: PaymentMarkRequest._write_status) PaymentMarkRequestStatus? status
});




}
/// @nodoc
class _$PaymentMarkRequestCopyWithImpl<$Res>
    implements $PaymentMarkRequestCopyWith<$Res> {
  _$PaymentMarkRequestCopyWithImpl(this._self, this._then);

  final PaymentMarkRequest _self;
  final $Res Function(PaymentMarkRequest) _then;

/// Create a copy of PaymentMarkRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? method = null,Object? status = freezed,}) {
  return _then(PaymentMarkRequest(
method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as PaymentMethod,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PaymentMarkRequestStatus?,
  ));
}

}


/// Adds pattern-matching-related methods to [PaymentMarkRequest].
extension PaymentMarkRequestPatterns on PaymentMarkRequest {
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

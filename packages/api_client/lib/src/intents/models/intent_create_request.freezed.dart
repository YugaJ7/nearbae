// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'intent_create_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$IntentCreateRequest {


/// Create a copy of IntentCreateRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IntentCreateRequestCopyWith<IntentCreateRequest> get copyWith => _$IntentCreateRequestCopyWithImpl<IntentCreateRequest>(this as IntentCreateRequest, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as IntentCreateRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IntentCreateRequest&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.platform, _this.platform) || other.platform == _this.platform)&&(identical(other.itemName, _this.itemName) || other.itemName == _this.itemName)&&(identical(other.amountInr, _this.amountInr) || other.amountInr == _this.amountInr)&&(identical(other.cartValueInr, _this.cartValueInr) || other.cartValueInr == _this.cartValueInr)&&(identical(other.freeDeliveryThresholdInr, _this.freeDeliveryThresholdInr) || other.freeDeliveryThresholdInr == _this.freeDeliveryThresholdInr)&&(identical(other.deliveryFeeInr, _this.deliveryFeeInr) || other.deliveryFeeInr == _this.deliveryFeeInr)&&(identical(other.radiusM, _this.radiusM) || other.radiusM == _this.radiusM)&&(identical(other.location, _this.location) || other.location == _this.location)&&(identical(other.landmark, _this.landmark) || other.landmark == _this.landmark)&&(identical(other.circleOnly, _this.circleOnly) || other.circleOnly == _this.circleOnly)&&(identical(other.womenOnly, _this.womenOnly) || other.womenOnly == _this.womenOnly));
}


@override
int get hashCode {
  final _this = this as IntentCreateRequest;
  return Object.hash(runtimeType,_this.mode,_this.platform,_this.itemName,_this.amountInr,_this.cartValueInr,_this.freeDeliveryThresholdInr,_this.deliveryFeeInr,_this.radiusM,_this.location,_this.landmark,_this.circleOnly,_this.womenOnly);
}

@override
String toString() {
  final _this = this as IntentCreateRequest;
  return 'IntentCreateRequest(mode: ${_this.mode}, platform: ${_this.platform}, itemName: ${_this.itemName}, amountInr: ${_this.amountInr}, cartValueInr: ${_this.cartValueInr}, freeDeliveryThresholdInr: ${_this.freeDeliveryThresholdInr}, deliveryFeeInr: ${_this.deliveryFeeInr}, radiusM: ${_this.radiusM}, location: ${_this.location}, landmark: ${_this.landmark}, circleOnly: ${_this.circleOnly}, womenOnly: ${_this.womenOnly})';
}


}

/// @nodoc
abstract mixin class $IntentCreateRequestCopyWith<$Res>  {
  factory $IntentCreateRequestCopyWith(IntentCreateRequest value, $Res Function(IntentCreateRequest) _then) = _$IntentCreateRequestCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, disallowNullValue: true, fromJson: IntentCreateRequest._read_mode, toJson: IntentCreateRequest._write_mode) IntentMode mode,@JsonKey(required: true, disallowNullValue: true, fromJson: IntentCreateRequest._read_platform, toJson: IntentCreateRequest._write_platform) Platform platform,@JsonKey(required: true, disallowNullValue: true) String itemName,@JsonKey(required: true, disallowNullValue: true, fromJson: IntentCreateRequest._read_amountInr, toJson: IntentCreateRequest._write_amountInr) int amountInr,@JsonKey(disallowNullValue: true, includeIfNull: false, fromJson: IntentCreateRequest._read_cartValueInr, toJson: IntentCreateRequest._write_cartValueInr) int? cartValueInr,@JsonKey(disallowNullValue: true, includeIfNull: false, fromJson: IntentCreateRequest._read_freeDeliveryThresholdInr, toJson: IntentCreateRequest._write_freeDeliveryThresholdInr) int? freeDeliveryThresholdInr,@JsonKey(disallowNullValue: true, includeIfNull: false, fromJson: IntentCreateRequest._read_deliveryFeeInr, toJson: IntentCreateRequest._write_deliveryFeeInr) int? deliveryFeeInr,@JsonKey(required: true, disallowNullValue: true, fromJson: IntentCreateRequest._read_radiusM, toJson: IntentCreateRequest._write_radiusM) RadiusM radiusM,@JsonKey(required: true, disallowNullValue: true) GeoPointInput location,@JsonKey(disallowNullValue: true, includeIfNull: false) String? landmark,@JsonKey(required: true, disallowNullValue: true) bool circleOnly,@JsonKey(required: true, disallowNullValue: true) bool womenOnly
});


$GeoPointInputCopyWith<$Res> get location;

}
/// @nodoc
class _$IntentCreateRequestCopyWithImpl<$Res>
    implements $IntentCreateRequestCopyWith<$Res> {
  _$IntentCreateRequestCopyWithImpl(this._self, this._then);

  final IntentCreateRequest _self;
  final $Res Function(IntentCreateRequest) _then;

/// Create a copy of IntentCreateRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? platform = null,Object? itemName = null,Object? amountInr = null,Object? cartValueInr = freezed,Object? freeDeliveryThresholdInr = freezed,Object? deliveryFeeInr = freezed,Object? radiusM = null,Object? location = null,Object? landmark = freezed,Object? circleOnly = null,Object? womenOnly = null,}) {
  return _then(IntentCreateRequest(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as IntentMode,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as Platform,itemName: null == itemName ? _self.itemName : itemName // ignore: cast_nullable_to_non_nullable
as String,amountInr: null == amountInr ? _self.amountInr : amountInr // ignore: cast_nullable_to_non_nullable
as int,cartValueInr: freezed == cartValueInr ? _self.cartValueInr : cartValueInr // ignore: cast_nullable_to_non_nullable
as int?,freeDeliveryThresholdInr: freezed == freeDeliveryThresholdInr ? _self.freeDeliveryThresholdInr : freeDeliveryThresholdInr // ignore: cast_nullable_to_non_nullable
as int?,deliveryFeeInr: freezed == deliveryFeeInr ? _self.deliveryFeeInr : deliveryFeeInr // ignore: cast_nullable_to_non_nullable
as int?,radiusM: null == radiusM ? _self.radiusM : radiusM // ignore: cast_nullable_to_non_nullable
as RadiusM,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as GeoPointInput,landmark: freezed == landmark ? _self.landmark : landmark // ignore: cast_nullable_to_non_nullable
as String?,circleOnly: null == circleOnly ? _self.circleOnly : circleOnly // ignore: cast_nullable_to_non_nullable
as bool,womenOnly: null == womenOnly ? _self.womenOnly : womenOnly // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of IntentCreateRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointInputCopyWith<$Res> get location {
  
  return $GeoPointInputCopyWith<$Res>(_self.location, (value) {
    return _then(_self.copyWith(location: value));
  });
}
}


/// Adds pattern-matching-related methods to [IntentCreateRequest].
extension IntentCreateRequestPatterns on IntentCreateRequest {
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

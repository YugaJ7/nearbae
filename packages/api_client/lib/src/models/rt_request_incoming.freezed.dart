// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rt_request_incoming.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RtRequestIncoming {


/// Create a copy of RtRequestIncoming
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RtRequestIncomingCopyWith<RtRequestIncoming> get copyWith => _$RtRequestIncomingCopyWithImpl<RtRequestIncoming>(this as RtRequestIncoming, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RtRequestIncoming;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RtRequestIncoming&&(identical(other.requestId, _this.requestId) || other.requestId == _this.requestId)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.distanceM, _this.distanceM) || other.distanceM == _this.distanceM)&&(identical(other.fromMode, _this.fromMode) || other.fromMode == _this.fromMode)&&(identical(other.toMode, _this.toMode) || other.toMode == _this.toMode)&&(identical(other.platform, _this.platform) || other.platform == _this.platform)&&(identical(other.amountInr, _this.amountInr) || other.amountInr == _this.amountInr)&&(identical(other.cartBeforeInr, _this.cartBeforeInr) || other.cartBeforeInr == _this.cartBeforeInr)&&(identical(other.cartAfterInr, _this.cartAfterInr) || other.cartAfterInr == _this.cartAfterInr)&&(identical(other.overFreeDeliveryInr, _this.overFreeDeliveryInr) || other.overFreeDeliveryInr == _this.overFreeDeliveryInr)&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as RtRequestIncoming;
  return Object.hash(runtimeType,_this.requestId,_this.expiresAt,_this.from,_this.distanceM,_this.fromMode,_this.toMode,_this.platform,_this.amountInr,_this.cartBeforeInr,_this.cartAfterInr,_this.overFreeDeliveryInr,_this.groupId,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as RtRequestIncoming;
  return 'RtRequestIncoming(requestId: ${_this.requestId}, expiresAt: ${_this.expiresAt}, from: ${_this.from}, distanceM: ${_this.distanceM}, fromMode: ${_this.fromMode}, toMode: ${_this.toMode}, platform: ${_this.platform}, amountInr: ${_this.amountInr}, cartBeforeInr: ${_this.cartBeforeInr}, cartAfterInr: ${_this.cartAfterInr}, overFreeDeliveryInr: ${_this.overFreeDeliveryInr}, groupId: ${_this.groupId}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $RtRequestIncomingCopyWith<$Res>  {
  factory $RtRequestIncomingCopyWith(RtRequestIncoming value, $Res Function(RtRequestIncoming) _then) = _$RtRequestIncomingCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, fromJson: RtRequestIncoming._read_requestId, toJson: RtRequestIncoming._write_requestId) ObjectId requestId,@JsonKey(required: true, disallowNullValue: true, fromJson: RtRequestIncoming._read_expiresAt, toJson: RtRequestIncoming._write_expiresAt) DateTime expiresAt,@JsonKey(required: true, disallowNullValue: true) PublicUser from,@JsonKey(required: true, disallowNullValue: true, fromJson: RtRequestIncoming._read_distanceM, toJson: RtRequestIncoming._write_distanceM) int distanceM,@JsonKey(required: true, disallowNullValue: true, fromJson: RtRequestIncoming._read_fromMode, toJson: RtRequestIncoming._write_fromMode) IntentMode fromMode,@JsonKey(required: true, disallowNullValue: true, fromJson: RtRequestIncoming._read_toMode, toJson: RtRequestIncoming._write_toMode) IntentMode toMode,@JsonKey(required: true, disallowNullValue: true, fromJson: RtRequestIncoming._read_platform, toJson: RtRequestIncoming._write_platform) Platform platform,@JsonKey(required: true, disallowNullValue: true, fromJson: RtRequestIncoming._read_amountInr, toJson: RtRequestIncoming._write_amountInr) int amountInr,@JsonKey(required: true, fromJson: RtRequestIncoming._read_cartBeforeInr, toJson: RtRequestIncoming._write_cartBeforeInr) int? cartBeforeInr,@JsonKey(required: true, fromJson: RtRequestIncoming._read_cartAfterInr, toJson: RtRequestIncoming._write_cartAfterInr) int? cartAfterInr,@JsonKey(required: true, fromJson: RtRequestIncoming._read_overFreeDeliveryInr, toJson: RtRequestIncoming._write_overFreeDeliveryInr) int? overFreeDeliveryInr,@JsonKey(required: true, fromJson: RtRequestIncoming._read_groupId, toJson: RtRequestIncoming._write_groupId) ObjectId? groupId,@JsonKey(readValue: RtRequestIncoming._extras, fromJson: RtRequestIncoming._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$ObjectIdCopyWith<$Res> get requestId;$PublicUserCopyWith<$Res> get from;$ObjectIdCopyWith<$Res>? get groupId;

}
/// @nodoc
class _$RtRequestIncomingCopyWithImpl<$Res>
    implements $RtRequestIncomingCopyWith<$Res> {
  _$RtRequestIncomingCopyWithImpl(this._self, this._then);

  final RtRequestIncoming _self;
  final $Res Function(RtRequestIncoming) _then;

/// Create a copy of RtRequestIncoming
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? requestId = null,Object? expiresAt = null,Object? from = null,Object? distanceM = null,Object? fromMode = null,Object? toMode = null,Object? platform = null,Object? amountInr = null,Object? cartBeforeInr = freezed,Object? cartAfterInr = freezed,Object? overFreeDeliveryInr = freezed,Object? groupId = freezed,Object? additionalProperties = null,}) {
  return _then(RtRequestIncoming(
requestId: null == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as ObjectId,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as PublicUser,distanceM: null == distanceM ? _self.distanceM : distanceM // ignore: cast_nullable_to_non_nullable
as int,fromMode: null == fromMode ? _self.fromMode : fromMode // ignore: cast_nullable_to_non_nullable
as IntentMode,toMode: null == toMode ? _self.toMode : toMode // ignore: cast_nullable_to_non_nullable
as IntentMode,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as Platform,amountInr: null == amountInr ? _self.amountInr : amountInr // ignore: cast_nullable_to_non_nullable
as int,cartBeforeInr: freezed == cartBeforeInr ? _self.cartBeforeInr : cartBeforeInr // ignore: cast_nullable_to_non_nullable
as int?,cartAfterInr: freezed == cartAfterInr ? _self.cartAfterInr : cartAfterInr // ignore: cast_nullable_to_non_nullable
as int?,overFreeDeliveryInr: freezed == overFreeDeliveryInr ? _self.overFreeDeliveryInr : overFreeDeliveryInr // ignore: cast_nullable_to_non_nullable
as int?,groupId: freezed == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as ObjectId?,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of RtRequestIncoming
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res> get requestId {
  
  return $ObjectIdCopyWith<$Res>(_self.requestId, (value) {
    return _then(_self.copyWith(requestId: value));
  });
}/// Create a copy of RtRequestIncoming
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PublicUserCopyWith<$Res> get from {
  
  return $PublicUserCopyWith<$Res>(_self.from, (value) {
    return _then(_self.copyWith(from: value));
  });
}/// Create a copy of RtRequestIncoming
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res>? get groupId {
    if (_self.groupId == null) {
    return null;
  }

  return $ObjectIdCopyWith<$Res>(_self.groupId!, (value) {
    return _then(_self.copyWith(groupId: value));
  });
}
}


/// Adds pattern-matching-related methods to [RtRequestIncoming].
extension RtRequestIncomingPatterns on RtRequestIncoming {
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

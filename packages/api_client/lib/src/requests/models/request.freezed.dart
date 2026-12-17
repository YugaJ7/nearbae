// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Request {


/// Create a copy of Request
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestCopyWith<Request> get copyWith => _$RequestCopyWithImpl<Request>(this as Request, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Request;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Request&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.to, _this.to) || other.to == _this.to)&&(identical(other.fromMode, _this.fromMode) || other.fromMode == _this.fromMode)&&(identical(other.toMode, _this.toMode) || other.toMode == _this.toMode)&&(identical(other.platform, _this.platform) || other.platform == _this.platform)&&(identical(other.amountInr, _this.amountInr) || other.amountInr == _this.amountInr)&&(identical(other.distanceM, _this.distanceM) || other.distanceM == _this.distanceM)&&(identical(other.cartBeforeInr, _this.cartBeforeInr) || other.cartBeforeInr == _this.cartBeforeInr)&&(identical(other.cartAfterInr, _this.cartAfterInr) || other.cartAfterInr == _this.cartAfterInr)&&(identical(other.overFreeDeliveryInr, _this.overFreeDeliveryInr) || other.overFreeDeliveryInr == _this.overFreeDeliveryInr)&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.cancelReason, _this.cancelReason) || other.cancelReason == _this.cancelReason)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.respondedAt, _this.respondedAt) || other.respondedAt == _this.respondedAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as Request;
  return Object.hash(runtimeType,_this.id,_this.from,_this.to,_this.fromMode,_this.toMode,_this.platform,_this.amountInr,_this.distanceM,_this.cartBeforeInr,_this.cartAfterInr,_this.overFreeDeliveryInr,_this.groupId,_this.status,_this.cancelReason,_this.expiresAt,_this.respondedAt,_this.createdAt,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as Request;
  return 'Request(id: ${_this.id}, from: ${_this.from}, to: ${_this.to}, fromMode: ${_this.fromMode}, toMode: ${_this.toMode}, platform: ${_this.platform}, amountInr: ${_this.amountInr}, distanceM: ${_this.distanceM}, cartBeforeInr: ${_this.cartBeforeInr}, cartAfterInr: ${_this.cartAfterInr}, overFreeDeliveryInr: ${_this.overFreeDeliveryInr}, groupId: ${_this.groupId}, status: ${_this.status}, cancelReason: ${_this.cancelReason}, expiresAt: ${_this.expiresAt}, respondedAt: ${_this.respondedAt}, createdAt: ${_this.createdAt}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $RequestCopyWith<$Res>  {
  factory $RequestCopyWith(Request value, $Res Function(Request) _then) = _$RequestCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, fromJson: Request._read_id, toJson: Request._write_id) ObjectId id,@JsonKey(required: true, disallowNullValue: true) PublicUser from,@JsonKey(required: true, disallowNullValue: true) PublicUser to,@JsonKey(required: true, disallowNullValue: true, fromJson: Request._read_fromMode, toJson: Request._write_fromMode) IntentMode fromMode,@JsonKey(required: true, disallowNullValue: true, fromJson: Request._read_toMode, toJson: Request._write_toMode) IntentMode toMode,@JsonKey(required: true, disallowNullValue: true, fromJson: Request._read_platform, toJson: Request._write_platform) Platform platform,@JsonKey(required: true, disallowNullValue: true, fromJson: Request._read_amountInr, toJson: Request._write_amountInr) int amountInr,@JsonKey(required: true, disallowNullValue: true, fromJson: Request._read_distanceM, toJson: Request._write_distanceM) int distanceM,@JsonKey(includeIfNull: false, fromJson: Request._read_cartBeforeInr, toJson: Request._write_cartBeforeInr) int? cartBeforeInr,@JsonKey(includeIfNull: false, fromJson: Request._read_cartAfterInr, toJson: Request._write_cartAfterInr) int? cartAfterInr,@JsonKey(includeIfNull: false, fromJson: Request._read_overFreeDeliveryInr, toJson: Request._write_overFreeDeliveryInr) int? overFreeDeliveryInr,@JsonKey(explicitJsonNullWhenNonNullField: true, fromJson: Request._read_groupId, toJson: Request._write_groupId) ObjectId? groupId,@JsonKey(required: true, disallowNullValue: true, fromJson: Request._read_status, toJson: Request._write_status) RequestStatus status,@JsonKey(includeIfNull: false, fromJson: Request._read_cancelReason, toJson: Request._write_cancelReason) RequestCancelReason? cancelReason,@JsonKey(required: true, disallowNullValue: true, fromJson: Request._read_expiresAt, toJson: Request._write_expiresAt) DateTime expiresAt,@JsonKey(includeIfNull: false, fromJson: Request._read_respondedAt, toJson: Request._write_respondedAt) DateTime? respondedAt,@JsonKey(required: true, disallowNullValue: true, fromJson: Request._read_createdAt, toJson: Request._write_createdAt) DateTime createdAt,@JsonKey(readValue: Request._extras, fromJson: Request._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$ObjectIdCopyWith<$Res> get id;$PublicUserCopyWith<$Res> get from;$PublicUserCopyWith<$Res> get to;$ObjectIdCopyWith<$Res>? get groupId;

}
/// @nodoc
class _$RequestCopyWithImpl<$Res>
    implements $RequestCopyWith<$Res> {
  _$RequestCopyWithImpl(this._self, this._then);

  final Request _self;
  final $Res Function(Request) _then;

/// Create a copy of Request
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? from = null,Object? to = null,Object? fromMode = null,Object? toMode = null,Object? platform = null,Object? amountInr = null,Object? distanceM = null,Object? cartBeforeInr = freezed,Object? cartAfterInr = freezed,Object? overFreeDeliveryInr = freezed,Object? groupId = freezed,Object? status = null,Object? cancelReason = freezed,Object? expiresAt = null,Object? respondedAt = freezed,Object? createdAt = null,Object? additionalProperties = null,}) {
  return _then(Request(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as ObjectId,from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as PublicUser,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as PublicUser,fromMode: null == fromMode ? _self.fromMode : fromMode // ignore: cast_nullable_to_non_nullable
as IntentMode,toMode: null == toMode ? _self.toMode : toMode // ignore: cast_nullable_to_non_nullable
as IntentMode,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as Platform,amountInr: null == amountInr ? _self.amountInr : amountInr // ignore: cast_nullable_to_non_nullable
as int,distanceM: null == distanceM ? _self.distanceM : distanceM // ignore: cast_nullable_to_non_nullable
as int,cartBeforeInr: freezed == cartBeforeInr ? _self.cartBeforeInr : cartBeforeInr // ignore: cast_nullable_to_non_nullable
as int?,cartAfterInr: freezed == cartAfterInr ? _self.cartAfterInr : cartAfterInr // ignore: cast_nullable_to_non_nullable
as int?,overFreeDeliveryInr: freezed == overFreeDeliveryInr ? _self.overFreeDeliveryInr : overFreeDeliveryInr // ignore: cast_nullable_to_non_nullable
as int?,groupId: freezed == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as ObjectId?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as RequestCancelReason?,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,respondedAt: freezed == respondedAt ? _self.respondedAt : respondedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of Request
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res> get id {
  
  return $ObjectIdCopyWith<$Res>(_self.id, (value) {
    return _then(_self.copyWith(id: value));
  });
}/// Create a copy of Request
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PublicUserCopyWith<$Res> get from {
  
  return $PublicUserCopyWith<$Res>(_self.from, (value) {
    return _then(_self.copyWith(from: value));
  });
}/// Create a copy of Request
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PublicUserCopyWith<$Res> get to {
  
  return $PublicUserCopyWith<$Res>(_self.to, (value) {
    return _then(_self.copyWith(to: value));
  });
}/// Create a copy of Request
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


/// Adds pattern-matching-related methods to [Request].
extension RequestPatterns on Request {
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

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'join_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RequestUser {

 String get id; String get name; int get ratingUp; int get ratingDown; AvatarColorId? get avatarColor; String? get verifiedCircleName;
/// Create a copy of RequestUser
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestUserCopyWith<RequestUser> get copyWith => _$RequestUserCopyWithImpl<RequestUser>(this as RequestUser, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RequestUser;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestUser&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.ratingUp, _this.ratingUp) || other.ratingUp == _this.ratingUp)&&(identical(other.ratingDown, _this.ratingDown) || other.ratingDown == _this.ratingDown)&&(identical(other.avatarColor, _this.avatarColor) || other.avatarColor == _this.avatarColor)&&(identical(other.verifiedCircleName, _this.verifiedCircleName) || other.verifiedCircleName == _this.verifiedCircleName));
}


@override
int get hashCode {
  final _this = this as RequestUser;
  return Object.hash(runtimeType,_this.id,_this.name,_this.ratingUp,_this.ratingDown,_this.avatarColor,_this.verifiedCircleName);
}

@override
String toString() {
  final _this = this as RequestUser;
  return 'RequestUser(id: ${_this.id}, name: ${_this.name}, ratingUp: ${_this.ratingUp}, ratingDown: ${_this.ratingDown}, avatarColor: ${_this.avatarColor}, verifiedCircleName: ${_this.verifiedCircleName})';
}


}

/// @nodoc
abstract mixin class $RequestUserCopyWith<$Res>  {
  factory $RequestUserCopyWith(RequestUser value, $Res Function(RequestUser) _then) = _$RequestUserCopyWithImpl;
@useResult
$Res call({
 String id, String name, int ratingUp, int ratingDown, AvatarColorId? avatarColor, String? verifiedCircleName
});




}
/// @nodoc
class _$RequestUserCopyWithImpl<$Res>
    implements $RequestUserCopyWith<$Res> {
  _$RequestUserCopyWithImpl(this._self, this._then);

  final RequestUser _self;
  final $Res Function(RequestUser) _then;

/// Create a copy of RequestUser
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? ratingUp = null,Object? ratingDown = null,Object? avatarColor = freezed,Object? verifiedCircleName = freezed,}) {
  return _then(RequestUser(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,ratingUp: null == ratingUp ? _self.ratingUp : ratingUp // ignore: cast_nullable_to_non_nullable
as int,ratingDown: null == ratingDown ? _self.ratingDown : ratingDown // ignore: cast_nullable_to_non_nullable
as int,avatarColor: freezed == avatarColor ? _self.avatarColor : avatarColor // ignore: cast_nullable_to_non_nullable
as AvatarColorId?,verifiedCircleName: freezed == verifiedCircleName ? _self.verifiedCircleName : verifiedCircleName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RequestUser].
extension RequestUserPatterns on RequestUser {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RequestUser value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RequestUser() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RequestUser value)  $default,){
final _that = this;
switch (_that) {
case _RequestUser():
return $default(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RequestUser value)?  $default,){
final _that = this;
switch (_that) {
case _RequestUser() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  int ratingUp,  int ratingDown,  AvatarColorId? avatarColor,  String? verifiedCircleName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RequestUser() when $default != null:
return $default(_that.id,_that.name,_that.ratingUp,_that.ratingDown,_that.avatarColor,_that.verifiedCircleName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  int ratingUp,  int ratingDown,  AvatarColorId? avatarColor,  String? verifiedCircleName)  $default,) {final _that = this;
switch (_that) {
case _RequestUser():
return $default(_that.id,_that.name,_that.ratingUp,_that.ratingDown,_that.avatarColor,_that.verifiedCircleName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  int ratingUp,  int ratingDown,  AvatarColorId? avatarColor,  String? verifiedCircleName)?  $default,) {final _that = this;
switch (_that) {
case _RequestUser() when $default != null:
return $default(_that.id,_that.name,_that.ratingUp,_that.ratingDown,_that.avatarColor,_that.verifiedCircleName);case _:
  return null;

}
}

}

/// @nodoc


class _RequestUser implements RequestUser {
  const _RequestUser({required this.id, required this.name, required this.ratingUp, required this.ratingDown, this.avatarColor, this.verifiedCircleName});
  

@override final  String id;
@override final  String name;
@override final  int ratingUp;
@override final  int ratingDown;
@override final  AvatarColorId? avatarColor;
@override final  String? verifiedCircleName;

/// Create a copy of RequestUser
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestUserCopyWith<_RequestUser> get copyWith => __$RequestUserCopyWithImpl<_RequestUser>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequestUser&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.ratingUp, ratingUp) || other.ratingUp == ratingUp)&&(identical(other.ratingDown, ratingDown) || other.ratingDown == ratingDown)&&(identical(other.avatarColor, avatarColor) || other.avatarColor == avatarColor)&&(identical(other.verifiedCircleName, verifiedCircleName) || other.verifiedCircleName == verifiedCircleName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,ratingUp,ratingDown,avatarColor,verifiedCircleName);
}

@override
String toString() {
    return 'RequestUser(id: $id, name: $name, ratingUp: $ratingUp, ratingDown: $ratingDown, avatarColor: $avatarColor, verifiedCircleName: $verifiedCircleName)';
}


}

/// @nodoc
abstract mixin class _$RequestUserCopyWith<$Res> implements $RequestUserCopyWith<$Res> {
  factory _$RequestUserCopyWith(_RequestUser value, $Res Function(_RequestUser) _then) = __$RequestUserCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, int ratingUp, int ratingDown, AvatarColorId? avatarColor, String? verifiedCircleName
});




}
/// @nodoc
class __$RequestUserCopyWithImpl<$Res>
    implements _$RequestUserCopyWith<$Res> {
  __$RequestUserCopyWithImpl(this._self, this._then);

  final _RequestUser _self;
  final $Res Function(_RequestUser) _then;

/// Create a copy of RequestUser
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? ratingUp = null,Object? ratingDown = null,Object? avatarColor = freezed,Object? verifiedCircleName = freezed,}) {
  return _then(_RequestUser(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,ratingUp: null == ratingUp ? _self.ratingUp : ratingUp // ignore: cast_nullable_to_non_nullable
as int,ratingDown: null == ratingDown ? _self.ratingDown : ratingDown // ignore: cast_nullable_to_non_nullable
as int,avatarColor: freezed == avatarColor ? _self.avatarColor : avatarColor // ignore: cast_nullable_to_non_nullable
as AvatarColorId?,verifiedCircleName: freezed == verifiedCircleName ? _self.verifiedCircleName : verifiedCircleName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$JoinRequest {

 String get id; RequestUser get from; RequestUser get to; IntentMode get fromMode; DeliveryPlatform get platform; IntentMode get toMode; int get amountInr; int get distanceM; RequestStatus get status; DateTime get expiresAt; DateTime get createdAt; int? get cartBeforeInr; int? get cartAfterInr; int? get overFreeDeliveryInr; String? get groupId; RequestCancelReason? get cancelReason; Duration get clockSkew;
/// Create a copy of JoinRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JoinRequestCopyWith<JoinRequest> get copyWith => _$JoinRequestCopyWithImpl<JoinRequest>(this as JoinRequest, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as JoinRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JoinRequest&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.to, _this.to) || other.to == _this.to)&&(identical(other.fromMode, _this.fromMode) || other.fromMode == _this.fromMode)&&(identical(other.platform, _this.platform) || other.platform == _this.platform)&&(identical(other.toMode, _this.toMode) || other.toMode == _this.toMode)&&(identical(other.amountInr, _this.amountInr) || other.amountInr == _this.amountInr)&&(identical(other.distanceM, _this.distanceM) || other.distanceM == _this.distanceM)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.cartBeforeInr, _this.cartBeforeInr) || other.cartBeforeInr == _this.cartBeforeInr)&&(identical(other.cartAfterInr, _this.cartAfterInr) || other.cartAfterInr == _this.cartAfterInr)&&(identical(other.overFreeDeliveryInr, _this.overFreeDeliveryInr) || other.overFreeDeliveryInr == _this.overFreeDeliveryInr)&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.cancelReason, _this.cancelReason) || other.cancelReason == _this.cancelReason)&&(identical(other.clockSkew, _this.clockSkew) || other.clockSkew == _this.clockSkew));
}


@override
int get hashCode {
  final _this = this as JoinRequest;
  return Object.hash(runtimeType,_this.id,_this.from,_this.to,_this.fromMode,_this.platform,_this.toMode,_this.amountInr,_this.distanceM,_this.status,_this.expiresAt,_this.createdAt,_this.cartBeforeInr,_this.cartAfterInr,_this.overFreeDeliveryInr,_this.groupId,_this.cancelReason,_this.clockSkew);
}

@override
String toString() {
  final _this = this as JoinRequest;
  return 'JoinRequest(id: ${_this.id}, from: ${_this.from}, to: ${_this.to}, fromMode: ${_this.fromMode}, platform: ${_this.platform}, toMode: ${_this.toMode}, amountInr: ${_this.amountInr}, distanceM: ${_this.distanceM}, status: ${_this.status}, expiresAt: ${_this.expiresAt}, createdAt: ${_this.createdAt}, cartBeforeInr: ${_this.cartBeforeInr}, cartAfterInr: ${_this.cartAfterInr}, overFreeDeliveryInr: ${_this.overFreeDeliveryInr}, groupId: ${_this.groupId}, cancelReason: ${_this.cancelReason}, clockSkew: ${_this.clockSkew})';
}


}

/// @nodoc
abstract mixin class $JoinRequestCopyWith<$Res>  {
  factory $JoinRequestCopyWith(JoinRequest value, $Res Function(JoinRequest) _then) = _$JoinRequestCopyWithImpl;
@useResult
$Res call({
 String id, RequestUser from, RequestUser to, IntentMode fromMode, DeliveryPlatform platform, IntentMode toMode, int amountInr, int distanceM, RequestStatus status, DateTime expiresAt, DateTime createdAt, int? cartBeforeInr, int? cartAfterInr, int? overFreeDeliveryInr, String? groupId, RequestCancelReason? cancelReason, Duration clockSkew
});


$RequestUserCopyWith<$Res> get from;$RequestUserCopyWith<$Res> get to;

}
/// @nodoc
class _$JoinRequestCopyWithImpl<$Res>
    implements $JoinRequestCopyWith<$Res> {
  _$JoinRequestCopyWithImpl(this._self, this._then);

  final JoinRequest _self;
  final $Res Function(JoinRequest) _then;

/// Create a copy of JoinRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? from = null,Object? to = null,Object? fromMode = null,Object? platform = null,Object? toMode = null,Object? amountInr = null,Object? distanceM = null,Object? status = null,Object? expiresAt = null,Object? createdAt = null,Object? cartBeforeInr = freezed,Object? cartAfterInr = freezed,Object? overFreeDeliveryInr = freezed,Object? groupId = freezed,Object? cancelReason = freezed,Object? clockSkew = null,}) {
  return _then(JoinRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as RequestUser,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as RequestUser,fromMode: null == fromMode ? _self.fromMode : fromMode // ignore: cast_nullable_to_non_nullable
as IntentMode,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as DeliveryPlatform,toMode: null == toMode ? _self.toMode : toMode // ignore: cast_nullable_to_non_nullable
as IntentMode,amountInr: null == amountInr ? _self.amountInr : amountInr // ignore: cast_nullable_to_non_nullable
as int,distanceM: null == distanceM ? _self.distanceM : distanceM // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,cartBeforeInr: freezed == cartBeforeInr ? _self.cartBeforeInr : cartBeforeInr // ignore: cast_nullable_to_non_nullable
as int?,cartAfterInr: freezed == cartAfterInr ? _self.cartAfterInr : cartAfterInr // ignore: cast_nullable_to_non_nullable
as int?,overFreeDeliveryInr: freezed == overFreeDeliveryInr ? _self.overFreeDeliveryInr : overFreeDeliveryInr // ignore: cast_nullable_to_non_nullable
as int?,groupId: freezed == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String?,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as RequestCancelReason?,clockSkew: null == clockSkew ? _self.clockSkew : clockSkew // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}
/// Create a copy of JoinRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RequestUserCopyWith<$Res> get from {
  
  return $RequestUserCopyWith<$Res>(_self.from, (value) {
    return _then(_self.copyWith(from: value));
  });
}/// Create a copy of JoinRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RequestUserCopyWith<$Res> get to {
  
  return $RequestUserCopyWith<$Res>(_self.to, (value) {
    return _then(_self.copyWith(to: value));
  });
}
}


/// Adds pattern-matching-related methods to [JoinRequest].
extension JoinRequestPatterns on JoinRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JoinRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JoinRequest() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JoinRequest value)  $default,){
final _that = this;
switch (_that) {
case _JoinRequest():
return $default(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JoinRequest value)?  $default,){
final _that = this;
switch (_that) {
case _JoinRequest() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  RequestUser from,  RequestUser to,  IntentMode fromMode,  DeliveryPlatform platform,  IntentMode toMode,  int amountInr,  int distanceM,  RequestStatus status,  DateTime expiresAt,  DateTime createdAt,  int? cartBeforeInr,  int? cartAfterInr,  int? overFreeDeliveryInr,  String? groupId,  RequestCancelReason? cancelReason,  Duration clockSkew)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JoinRequest() when $default != null:
return $default(_that.id,_that.from,_that.to,_that.fromMode,_that.platform,_that.toMode,_that.amountInr,_that.distanceM,_that.status,_that.expiresAt,_that.createdAt,_that.cartBeforeInr,_that.cartAfterInr,_that.overFreeDeliveryInr,_that.groupId,_that.cancelReason,_that.clockSkew);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  RequestUser from,  RequestUser to,  IntentMode fromMode,  DeliveryPlatform platform,  IntentMode toMode,  int amountInr,  int distanceM,  RequestStatus status,  DateTime expiresAt,  DateTime createdAt,  int? cartBeforeInr,  int? cartAfterInr,  int? overFreeDeliveryInr,  String? groupId,  RequestCancelReason? cancelReason,  Duration clockSkew)  $default,) {final _that = this;
switch (_that) {
case _JoinRequest():
return $default(_that.id,_that.from,_that.to,_that.fromMode,_that.platform,_that.toMode,_that.amountInr,_that.distanceM,_that.status,_that.expiresAt,_that.createdAt,_that.cartBeforeInr,_that.cartAfterInr,_that.overFreeDeliveryInr,_that.groupId,_that.cancelReason,_that.clockSkew);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  RequestUser from,  RequestUser to,  IntentMode fromMode,  DeliveryPlatform platform,  IntentMode toMode,  int amountInr,  int distanceM,  RequestStatus status,  DateTime expiresAt,  DateTime createdAt,  int? cartBeforeInr,  int? cartAfterInr,  int? overFreeDeliveryInr,  String? groupId,  RequestCancelReason? cancelReason,  Duration clockSkew)?  $default,) {final _that = this;
switch (_that) {
case _JoinRequest() when $default != null:
return $default(_that.id,_that.from,_that.to,_that.fromMode,_that.platform,_that.toMode,_that.amountInr,_that.distanceM,_that.status,_that.expiresAt,_that.createdAt,_that.cartBeforeInr,_that.cartAfterInr,_that.overFreeDeliveryInr,_that.groupId,_that.cancelReason,_that.clockSkew);case _:
  return null;

}
}

}

/// @nodoc


class _JoinRequest implements JoinRequest {
  const _JoinRequest({required this.id, required this.from, required this.to, required this.fromMode, required this.platform, required this.toMode, required this.amountInr, required this.distanceM, required this.status, required this.expiresAt, required this.createdAt, this.cartBeforeInr, this.cartAfterInr, this.overFreeDeliveryInr, this.groupId, this.cancelReason, this.clockSkew = Duration.zero});
  

@override final  String id;
@override final  RequestUser from;
@override final  RequestUser to;
@override final  IntentMode fromMode;
@override final  DeliveryPlatform platform;
@override final  IntentMode toMode;
@override final  int amountInr;
@override final  int distanceM;
@override final  RequestStatus status;
@override final  DateTime expiresAt;
@override final  DateTime createdAt;
@override final  int? cartBeforeInr;
@override final  int? cartAfterInr;
@override final  int? overFreeDeliveryInr;
@override final  String? groupId;
@override final  RequestCancelReason? cancelReason;
@override@JsonKey() final  Duration clockSkew;

/// Create a copy of JoinRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JoinRequestCopyWith<_JoinRequest> get copyWith => __$JoinRequestCopyWithImpl<_JoinRequest>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JoinRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to)&&(identical(other.fromMode, fromMode) || other.fromMode == fromMode)&&(identical(other.platform, platform) || other.platform == platform)&&(identical(other.toMode, toMode) || other.toMode == toMode)&&(identical(other.amountInr, amountInr) || other.amountInr == amountInr)&&(identical(other.distanceM, distanceM) || other.distanceM == distanceM)&&(identical(other.status, status) || other.status == status)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.cartBeforeInr, cartBeforeInr) || other.cartBeforeInr == cartBeforeInr)&&(identical(other.cartAfterInr, cartAfterInr) || other.cartAfterInr == cartAfterInr)&&(identical(other.overFreeDeliveryInr, overFreeDeliveryInr) || other.overFreeDeliveryInr == overFreeDeliveryInr)&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.cancelReason, cancelReason) || other.cancelReason == cancelReason)&&(identical(other.clockSkew, clockSkew) || other.clockSkew == clockSkew));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,from,to,fromMode,platform,toMode,amountInr,distanceM,status,expiresAt,createdAt,cartBeforeInr,cartAfterInr,overFreeDeliveryInr,groupId,cancelReason,clockSkew);
}

@override
String toString() {
    return 'JoinRequest(id: $id, from: $from, to: $to, fromMode: $fromMode, platform: $platform, toMode: $toMode, amountInr: $amountInr, distanceM: $distanceM, status: $status, expiresAt: $expiresAt, createdAt: $createdAt, cartBeforeInr: $cartBeforeInr, cartAfterInr: $cartAfterInr, overFreeDeliveryInr: $overFreeDeliveryInr, groupId: $groupId, cancelReason: $cancelReason, clockSkew: $clockSkew)';
}


}

/// @nodoc
abstract mixin class _$JoinRequestCopyWith<$Res> implements $JoinRequestCopyWith<$Res> {
  factory _$JoinRequestCopyWith(_JoinRequest value, $Res Function(_JoinRequest) _then) = __$JoinRequestCopyWithImpl;
@override @useResult
$Res call({
 String id, RequestUser from, RequestUser to, IntentMode fromMode, DeliveryPlatform platform, IntentMode toMode, int amountInr, int distanceM, RequestStatus status, DateTime expiresAt, DateTime createdAt, int? cartBeforeInr, int? cartAfterInr, int? overFreeDeliveryInr, String? groupId, RequestCancelReason? cancelReason, Duration clockSkew
});


@override $RequestUserCopyWith<$Res> get from;@override $RequestUserCopyWith<$Res> get to;

}
/// @nodoc
class __$JoinRequestCopyWithImpl<$Res>
    implements _$JoinRequestCopyWith<$Res> {
  __$JoinRequestCopyWithImpl(this._self, this._then);

  final _JoinRequest _self;
  final $Res Function(_JoinRequest) _then;

/// Create a copy of JoinRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? from = null,Object? to = null,Object? fromMode = null,Object? platform = null,Object? toMode = null,Object? amountInr = null,Object? distanceM = null,Object? status = null,Object? expiresAt = null,Object? createdAt = null,Object? cartBeforeInr = freezed,Object? cartAfterInr = freezed,Object? overFreeDeliveryInr = freezed,Object? groupId = freezed,Object? cancelReason = freezed,Object? clockSkew = null,}) {
  return _then(_JoinRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as RequestUser,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as RequestUser,fromMode: null == fromMode ? _self.fromMode : fromMode // ignore: cast_nullable_to_non_nullable
as IntentMode,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as DeliveryPlatform,toMode: null == toMode ? _self.toMode : toMode // ignore: cast_nullable_to_non_nullable
as IntentMode,amountInr: null == amountInr ? _self.amountInr : amountInr // ignore: cast_nullable_to_non_nullable
as int,distanceM: null == distanceM ? _self.distanceM : distanceM // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,cartBeforeInr: freezed == cartBeforeInr ? _self.cartBeforeInr : cartBeforeInr // ignore: cast_nullable_to_non_nullable
as int?,cartAfterInr: freezed == cartAfterInr ? _self.cartAfterInr : cartAfterInr // ignore: cast_nullable_to_non_nullable
as int?,overFreeDeliveryInr: freezed == overFreeDeliveryInr ? _self.overFreeDeliveryInr : overFreeDeliveryInr // ignore: cast_nullable_to_non_nullable
as int?,groupId: freezed == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String?,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as RequestCancelReason?,clockSkew: null == clockSkew ? _self.clockSkew : clockSkew // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}

/// Create a copy of JoinRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RequestUserCopyWith<$Res> get from {
  
  return $RequestUserCopyWith<$Res>(_self.from, (value) {
    return _then(_self.copyWith(from: value));
  });
}/// Create a copy of JoinRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RequestUserCopyWith<$Res> get to {
  
  return $RequestUserCopyWith<$Res>(_self.to, (value) {
    return _then(_self.copyWith(to: value));
  });
}
}

/// @nodoc
mixin _$RequestAcceptance {

 JoinRequest get request; String get groupId;
/// Create a copy of RequestAcceptance
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestAcceptanceCopyWith<RequestAcceptance> get copyWith => _$RequestAcceptanceCopyWithImpl<RequestAcceptance>(this as RequestAcceptance, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RequestAcceptance;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestAcceptance&&(identical(other.request, _this.request) || other.request == _this.request)&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId));
}


@override
int get hashCode {
  final _this = this as RequestAcceptance;
  return Object.hash(runtimeType,_this.request,_this.groupId);
}

@override
String toString() {
  final _this = this as RequestAcceptance;
  return 'RequestAcceptance(request: ${_this.request}, groupId: ${_this.groupId})';
}


}

/// @nodoc
abstract mixin class $RequestAcceptanceCopyWith<$Res>  {
  factory $RequestAcceptanceCopyWith(RequestAcceptance value, $Res Function(RequestAcceptance) _then) = _$RequestAcceptanceCopyWithImpl;
@useResult
$Res call({
 JoinRequest request, String groupId
});


$JoinRequestCopyWith<$Res> get request;

}
/// @nodoc
class _$RequestAcceptanceCopyWithImpl<$Res>
    implements $RequestAcceptanceCopyWith<$Res> {
  _$RequestAcceptanceCopyWithImpl(this._self, this._then);

  final RequestAcceptance _self;
  final $Res Function(RequestAcceptance) _then;

/// Create a copy of RequestAcceptance
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? request = null,Object? groupId = null,}) {
  return _then(RequestAcceptance(
request: null == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as JoinRequest,groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of RequestAcceptance
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$JoinRequestCopyWith<$Res> get request {
  
  return $JoinRequestCopyWith<$Res>(_self.request, (value) {
    return _then(_self.copyWith(request: value));
  });
}
}


/// Adds pattern-matching-related methods to [RequestAcceptance].
extension RequestAcceptancePatterns on RequestAcceptance {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RequestAcceptance value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RequestAcceptance() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RequestAcceptance value)  $default,){
final _that = this;
switch (_that) {
case _RequestAcceptance():
return $default(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RequestAcceptance value)?  $default,){
final _that = this;
switch (_that) {
case _RequestAcceptance() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( JoinRequest request,  String groupId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RequestAcceptance() when $default != null:
return $default(_that.request,_that.groupId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( JoinRequest request,  String groupId)  $default,) {final _that = this;
switch (_that) {
case _RequestAcceptance():
return $default(_that.request,_that.groupId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( JoinRequest request,  String groupId)?  $default,) {final _that = this;
switch (_that) {
case _RequestAcceptance() when $default != null:
return $default(_that.request,_that.groupId);case _:
  return null;

}
}

}

/// @nodoc


class _RequestAcceptance implements RequestAcceptance {
  const _RequestAcceptance({required this.request, required this.groupId});
  

@override final  JoinRequest request;
@override final  String groupId;

/// Create a copy of RequestAcceptance
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestAcceptanceCopyWith<_RequestAcceptance> get copyWith => __$RequestAcceptanceCopyWithImpl<_RequestAcceptance>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequestAcceptance&&(identical(other.request, request) || other.request == request)&&(identical(other.groupId, groupId) || other.groupId == groupId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,request,groupId);
}

@override
String toString() {
    return 'RequestAcceptance(request: $request, groupId: $groupId)';
}


}

/// @nodoc
abstract mixin class _$RequestAcceptanceCopyWith<$Res> implements $RequestAcceptanceCopyWith<$Res> {
  factory _$RequestAcceptanceCopyWith(_RequestAcceptance value, $Res Function(_RequestAcceptance) _then) = __$RequestAcceptanceCopyWithImpl;
@override @useResult
$Res call({
 JoinRequest request, String groupId
});


@override $JoinRequestCopyWith<$Res> get request;

}
/// @nodoc
class __$RequestAcceptanceCopyWithImpl<$Res>
    implements _$RequestAcceptanceCopyWith<$Res> {
  __$RequestAcceptanceCopyWithImpl(this._self, this._then);

  final _RequestAcceptance _self;
  final $Res Function(_RequestAcceptance) _then;

/// Create a copy of RequestAcceptance
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? request = null,Object? groupId = null,}) {
  return _then(_RequestAcceptance(
request: null == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as JoinRequest,groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of RequestAcceptance
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$JoinRequestCopyWith<$Res> get request {
  
  return $JoinRequestCopyWith<$Res>(_self.request, (value) {
    return _then(_self.copyWith(request: value));
  });
}
}

/// @nodoc
mixin _$RequestUpdate {

 String get requestId; RequestStatus get status; String get counterpartName; RequestCancelReason? get cancelReason; String? get groupId;
/// Create a copy of RequestUpdate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestUpdateCopyWith<RequestUpdate> get copyWith => _$RequestUpdateCopyWithImpl<RequestUpdate>(this as RequestUpdate, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RequestUpdate;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestUpdate&&(identical(other.requestId, _this.requestId) || other.requestId == _this.requestId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.counterpartName, _this.counterpartName) || other.counterpartName == _this.counterpartName)&&(identical(other.cancelReason, _this.cancelReason) || other.cancelReason == _this.cancelReason)&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId));
}


@override
int get hashCode {
  final _this = this as RequestUpdate;
  return Object.hash(runtimeType,_this.requestId,_this.status,_this.counterpartName,_this.cancelReason,_this.groupId);
}

@override
String toString() {
  final _this = this as RequestUpdate;
  return 'RequestUpdate(requestId: ${_this.requestId}, status: ${_this.status}, counterpartName: ${_this.counterpartName}, cancelReason: ${_this.cancelReason}, groupId: ${_this.groupId})';
}


}

/// @nodoc
abstract mixin class $RequestUpdateCopyWith<$Res>  {
  factory $RequestUpdateCopyWith(RequestUpdate value, $Res Function(RequestUpdate) _then) = _$RequestUpdateCopyWithImpl;
@useResult
$Res call({
 String requestId, RequestStatus status, String counterpartName, RequestCancelReason? cancelReason, String? groupId
});




}
/// @nodoc
class _$RequestUpdateCopyWithImpl<$Res>
    implements $RequestUpdateCopyWith<$Res> {
  _$RequestUpdateCopyWithImpl(this._self, this._then);

  final RequestUpdate _self;
  final $Res Function(RequestUpdate) _then;

/// Create a copy of RequestUpdate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? requestId = null,Object? status = null,Object? counterpartName = null,Object? cancelReason = freezed,Object? groupId = freezed,}) {
  return _then(RequestUpdate(
requestId: null == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,counterpartName: null == counterpartName ? _self.counterpartName : counterpartName // ignore: cast_nullable_to_non_nullable
as String,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as RequestCancelReason?,groupId: freezed == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RequestUpdate].
extension RequestUpdatePatterns on RequestUpdate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RequestUpdate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RequestUpdate() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RequestUpdate value)  $default,){
final _that = this;
switch (_that) {
case _RequestUpdate():
return $default(_that);case _:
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RequestUpdate value)?  $default,){
final _that = this;
switch (_that) {
case _RequestUpdate() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String requestId,  RequestStatus status,  String counterpartName,  RequestCancelReason? cancelReason,  String? groupId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RequestUpdate() when $default != null:
return $default(_that.requestId,_that.status,_that.counterpartName,_that.cancelReason,_that.groupId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String requestId,  RequestStatus status,  String counterpartName,  RequestCancelReason? cancelReason,  String? groupId)  $default,) {final _that = this;
switch (_that) {
case _RequestUpdate():
return $default(_that.requestId,_that.status,_that.counterpartName,_that.cancelReason,_that.groupId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String requestId,  RequestStatus status,  String counterpartName,  RequestCancelReason? cancelReason,  String? groupId)?  $default,) {final _that = this;
switch (_that) {
case _RequestUpdate() when $default != null:
return $default(_that.requestId,_that.status,_that.counterpartName,_that.cancelReason,_that.groupId);case _:
  return null;

}
}

}

/// @nodoc


class _RequestUpdate implements RequestUpdate {
  const _RequestUpdate({required this.requestId, required this.status, required this.counterpartName, this.cancelReason, this.groupId});
  

@override final  String requestId;
@override final  RequestStatus status;
@override final  String counterpartName;
@override final  RequestCancelReason? cancelReason;
@override final  String? groupId;

/// Create a copy of RequestUpdate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestUpdateCopyWith<_RequestUpdate> get copyWith => __$RequestUpdateCopyWithImpl<_RequestUpdate>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequestUpdate&&(identical(other.requestId, requestId) || other.requestId == requestId)&&(identical(other.status, status) || other.status == status)&&(identical(other.counterpartName, counterpartName) || other.counterpartName == counterpartName)&&(identical(other.cancelReason, cancelReason) || other.cancelReason == cancelReason)&&(identical(other.groupId, groupId) || other.groupId == groupId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,requestId,status,counterpartName,cancelReason,groupId);
}

@override
String toString() {
    return 'RequestUpdate(requestId: $requestId, status: $status, counterpartName: $counterpartName, cancelReason: $cancelReason, groupId: $groupId)';
}


}

/// @nodoc
abstract mixin class _$RequestUpdateCopyWith<$Res> implements $RequestUpdateCopyWith<$Res> {
  factory _$RequestUpdateCopyWith(_RequestUpdate value, $Res Function(_RequestUpdate) _then) = __$RequestUpdateCopyWithImpl;
@override @useResult
$Res call({
 String requestId, RequestStatus status, String counterpartName, RequestCancelReason? cancelReason, String? groupId
});




}
/// @nodoc
class __$RequestUpdateCopyWithImpl<$Res>
    implements _$RequestUpdateCopyWith<$Res> {
  __$RequestUpdateCopyWithImpl(this._self, this._then);

  final _RequestUpdate _self;
  final $Res Function(_RequestUpdate) _then;

/// Create a copy of RequestUpdate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? requestId = null,Object? status = null,Object? counterpartName = null,Object? cancelReason = freezed,Object? groupId = freezed,}) {
  return _then(_RequestUpdate(
requestId: null == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,counterpartName: null == counterpartName ? _self.counterpartName : counterpartName // ignore: cast_nullable_to_non_nullable
as String,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as RequestCancelReason?,groupId: freezed == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on

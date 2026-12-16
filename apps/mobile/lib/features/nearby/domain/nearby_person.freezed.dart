// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'nearby_person.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NearbyPerson {

 String get intentId; String get userId; String get firstName; IntentMode get mode; DeliveryPlatform get platform; bool get samePlatform; String get itemName; int get amountInr; int get distanceM; int get ratingUp; int get ratingDown; DateTime get createdAt; DateTime get expiresAt; String? get photoUrl; AvatarColorId? get avatarColor; int? get cartValueInr; int? get freeDeliveryGapInr; String? get landmark; String? get circleName;
/// Create a copy of NearbyPerson
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NearbyPersonCopyWith<NearbyPerson> get copyWith => _$NearbyPersonCopyWithImpl<NearbyPerson>(this as NearbyPerson, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NearbyPerson;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NearbyPerson&&(identical(other.intentId, _this.intentId) || other.intentId == _this.intentId)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.platform, _this.platform) || other.platform == _this.platform)&&(identical(other.samePlatform, _this.samePlatform) || other.samePlatform == _this.samePlatform)&&(identical(other.itemName, _this.itemName) || other.itemName == _this.itemName)&&(identical(other.amountInr, _this.amountInr) || other.amountInr == _this.amountInr)&&(identical(other.distanceM, _this.distanceM) || other.distanceM == _this.distanceM)&&(identical(other.ratingUp, _this.ratingUp) || other.ratingUp == _this.ratingUp)&&(identical(other.ratingDown, _this.ratingDown) || other.ratingDown == _this.ratingDown)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.photoUrl, _this.photoUrl) || other.photoUrl == _this.photoUrl)&&(identical(other.avatarColor, _this.avatarColor) || other.avatarColor == _this.avatarColor)&&(identical(other.cartValueInr, _this.cartValueInr) || other.cartValueInr == _this.cartValueInr)&&(identical(other.freeDeliveryGapInr, _this.freeDeliveryGapInr) || other.freeDeliveryGapInr == _this.freeDeliveryGapInr)&&(identical(other.landmark, _this.landmark) || other.landmark == _this.landmark)&&(identical(other.circleName, _this.circleName) || other.circleName == _this.circleName));
}


@override
int get hashCode {
  final _this = this as NearbyPerson;
  return Object.hashAll([runtimeType,_this.intentId,_this.userId,_this.firstName,_this.mode,_this.platform,_this.samePlatform,_this.itemName,_this.amountInr,_this.distanceM,_this.ratingUp,_this.ratingDown,_this.createdAt,_this.expiresAt,_this.photoUrl,_this.avatarColor,_this.cartValueInr,_this.freeDeliveryGapInr,_this.landmark,_this.circleName]);
}

@override
String toString() {
  final _this = this as NearbyPerson;
  return 'NearbyPerson(intentId: ${_this.intentId}, userId: ${_this.userId}, firstName: ${_this.firstName}, mode: ${_this.mode}, platform: ${_this.platform}, samePlatform: ${_this.samePlatform}, itemName: ${_this.itemName}, amountInr: ${_this.amountInr}, distanceM: ${_this.distanceM}, ratingUp: ${_this.ratingUp}, ratingDown: ${_this.ratingDown}, createdAt: ${_this.createdAt}, expiresAt: ${_this.expiresAt}, photoUrl: ${_this.photoUrl}, avatarColor: ${_this.avatarColor}, cartValueInr: ${_this.cartValueInr}, freeDeliveryGapInr: ${_this.freeDeliveryGapInr}, landmark: ${_this.landmark}, circleName: ${_this.circleName})';
}


}

/// @nodoc
abstract mixin class $NearbyPersonCopyWith<$Res>  {
  factory $NearbyPersonCopyWith(NearbyPerson value, $Res Function(NearbyPerson) _then) = _$NearbyPersonCopyWithImpl;
@useResult
$Res call({
 String intentId, String userId, String firstName, IntentMode mode, DeliveryPlatform platform, bool samePlatform, String itemName, int amountInr, int distanceM, int ratingUp, int ratingDown, DateTime createdAt, DateTime expiresAt, String? photoUrl, AvatarColorId? avatarColor, int? cartValueInr, int? freeDeliveryGapInr, String? landmark, String? circleName
});




}
/// @nodoc
class _$NearbyPersonCopyWithImpl<$Res>
    implements $NearbyPersonCopyWith<$Res> {
  _$NearbyPersonCopyWithImpl(this._self, this._then);

  final NearbyPerson _self;
  final $Res Function(NearbyPerson) _then;

/// Create a copy of NearbyPerson
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? intentId = null,Object? userId = null,Object? firstName = null,Object? mode = null,Object? platform = null,Object? samePlatform = null,Object? itemName = null,Object? amountInr = null,Object? distanceM = null,Object? ratingUp = null,Object? ratingDown = null,Object? createdAt = null,Object? expiresAt = null,Object? photoUrl = freezed,Object? avatarColor = freezed,Object? cartValueInr = freezed,Object? freeDeliveryGapInr = freezed,Object? landmark = freezed,Object? circleName = freezed,}) {
  return _then(NearbyPerson(
intentId: null == intentId ? _self.intentId : intentId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as IntentMode,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as DeliveryPlatform,samePlatform: null == samePlatform ? _self.samePlatform : samePlatform // ignore: cast_nullable_to_non_nullable
as bool,itemName: null == itemName ? _self.itemName : itemName // ignore: cast_nullable_to_non_nullable
as String,amountInr: null == amountInr ? _self.amountInr : amountInr // ignore: cast_nullable_to_non_nullable
as int,distanceM: null == distanceM ? _self.distanceM : distanceM // ignore: cast_nullable_to_non_nullable
as int,ratingUp: null == ratingUp ? _self.ratingUp : ratingUp // ignore: cast_nullable_to_non_nullable
as int,ratingDown: null == ratingDown ? _self.ratingDown : ratingDown // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,avatarColor: freezed == avatarColor ? _self.avatarColor : avatarColor // ignore: cast_nullable_to_non_nullable
as AvatarColorId?,cartValueInr: freezed == cartValueInr ? _self.cartValueInr : cartValueInr // ignore: cast_nullable_to_non_nullable
as int?,freeDeliveryGapInr: freezed == freeDeliveryGapInr ? _self.freeDeliveryGapInr : freeDeliveryGapInr // ignore: cast_nullable_to_non_nullable
as int?,landmark: freezed == landmark ? _self.landmark : landmark // ignore: cast_nullable_to_non_nullable
as String?,circleName: freezed == circleName ? _self.circleName : circleName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [NearbyPerson].
extension NearbyPersonPatterns on NearbyPerson {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NearbyPerson value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NearbyPerson() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NearbyPerson value)  $default,){
final _that = this;
switch (_that) {
case _NearbyPerson():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NearbyPerson value)?  $default,){
final _that = this;
switch (_that) {
case _NearbyPerson() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String intentId,  String userId,  String firstName,  IntentMode mode,  DeliveryPlatform platform,  bool samePlatform,  String itemName,  int amountInr,  int distanceM,  int ratingUp,  int ratingDown,  DateTime createdAt,  DateTime expiresAt,  String? photoUrl,  AvatarColorId? avatarColor,  int? cartValueInr,  int? freeDeliveryGapInr,  String? landmark,  String? circleName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NearbyPerson() when $default != null:
return $default(_that.intentId,_that.userId,_that.firstName,_that.mode,_that.platform,_that.samePlatform,_that.itemName,_that.amountInr,_that.distanceM,_that.ratingUp,_that.ratingDown,_that.createdAt,_that.expiresAt,_that.photoUrl,_that.avatarColor,_that.cartValueInr,_that.freeDeliveryGapInr,_that.landmark,_that.circleName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String intentId,  String userId,  String firstName,  IntentMode mode,  DeliveryPlatform platform,  bool samePlatform,  String itemName,  int amountInr,  int distanceM,  int ratingUp,  int ratingDown,  DateTime createdAt,  DateTime expiresAt,  String? photoUrl,  AvatarColorId? avatarColor,  int? cartValueInr,  int? freeDeliveryGapInr,  String? landmark,  String? circleName)  $default,) {final _that = this;
switch (_that) {
case _NearbyPerson():
return $default(_that.intentId,_that.userId,_that.firstName,_that.mode,_that.platform,_that.samePlatform,_that.itemName,_that.amountInr,_that.distanceM,_that.ratingUp,_that.ratingDown,_that.createdAt,_that.expiresAt,_that.photoUrl,_that.avatarColor,_that.cartValueInr,_that.freeDeliveryGapInr,_that.landmark,_that.circleName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String intentId,  String userId,  String firstName,  IntentMode mode,  DeliveryPlatform platform,  bool samePlatform,  String itemName,  int amountInr,  int distanceM,  int ratingUp,  int ratingDown,  DateTime createdAt,  DateTime expiresAt,  String? photoUrl,  AvatarColorId? avatarColor,  int? cartValueInr,  int? freeDeliveryGapInr,  String? landmark,  String? circleName)?  $default,) {final _that = this;
switch (_that) {
case _NearbyPerson() when $default != null:
return $default(_that.intentId,_that.userId,_that.firstName,_that.mode,_that.platform,_that.samePlatform,_that.itemName,_that.amountInr,_that.distanceM,_that.ratingUp,_that.ratingDown,_that.createdAt,_that.expiresAt,_that.photoUrl,_that.avatarColor,_that.cartValueInr,_that.freeDeliveryGapInr,_that.landmark,_that.circleName);case _:
  return null;

}
}

}

/// @nodoc


class _NearbyPerson implements NearbyPerson {
  const _NearbyPerson({required this.intentId, required this.userId, required this.firstName, required this.mode, required this.platform, required this.samePlatform, required this.itemName, required this.amountInr, required this.distanceM, required this.ratingUp, required this.ratingDown, required this.createdAt, required this.expiresAt, this.photoUrl, this.avatarColor, this.cartValueInr, this.freeDeliveryGapInr, this.landmark, this.circleName});
  

@override final  String intentId;
@override final  String userId;
@override final  String firstName;
@override final  IntentMode mode;
@override final  DeliveryPlatform platform;
@override final  bool samePlatform;
@override final  String itemName;
@override final  int amountInr;
@override final  int distanceM;
@override final  int ratingUp;
@override final  int ratingDown;
@override final  DateTime createdAt;
@override final  DateTime expiresAt;
@override final  String? photoUrl;
@override final  AvatarColorId? avatarColor;
@override final  int? cartValueInr;
@override final  int? freeDeliveryGapInr;
@override final  String? landmark;
@override final  String? circleName;

/// Create a copy of NearbyPerson
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NearbyPersonCopyWith<_NearbyPerson> get copyWith => __$NearbyPersonCopyWithImpl<_NearbyPerson>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NearbyPerson&&(identical(other.intentId, intentId) || other.intentId == intentId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.platform, platform) || other.platform == platform)&&(identical(other.samePlatform, samePlatform) || other.samePlatform == samePlatform)&&(identical(other.itemName, itemName) || other.itemName == itemName)&&(identical(other.amountInr, amountInr) || other.amountInr == amountInr)&&(identical(other.distanceM, distanceM) || other.distanceM == distanceM)&&(identical(other.ratingUp, ratingUp) || other.ratingUp == ratingUp)&&(identical(other.ratingDown, ratingDown) || other.ratingDown == ratingDown)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl)&&(identical(other.avatarColor, avatarColor) || other.avatarColor == avatarColor)&&(identical(other.cartValueInr, cartValueInr) || other.cartValueInr == cartValueInr)&&(identical(other.freeDeliveryGapInr, freeDeliveryGapInr) || other.freeDeliveryGapInr == freeDeliveryGapInr)&&(identical(other.landmark, landmark) || other.landmark == landmark)&&(identical(other.circleName, circleName) || other.circleName == circleName));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,intentId,userId,firstName,mode,platform,samePlatform,itemName,amountInr,distanceM,ratingUp,ratingDown,createdAt,expiresAt,photoUrl,avatarColor,cartValueInr,freeDeliveryGapInr,landmark,circleName]);
}

@override
String toString() {
    return 'NearbyPerson(intentId: $intentId, userId: $userId, firstName: $firstName, mode: $mode, platform: $platform, samePlatform: $samePlatform, itemName: $itemName, amountInr: $amountInr, distanceM: $distanceM, ratingUp: $ratingUp, ratingDown: $ratingDown, createdAt: $createdAt, expiresAt: $expiresAt, photoUrl: $photoUrl, avatarColor: $avatarColor, cartValueInr: $cartValueInr, freeDeliveryGapInr: $freeDeliveryGapInr, landmark: $landmark, circleName: $circleName)';
}


}

/// @nodoc
abstract mixin class _$NearbyPersonCopyWith<$Res> implements $NearbyPersonCopyWith<$Res> {
  factory _$NearbyPersonCopyWith(_NearbyPerson value, $Res Function(_NearbyPerson) _then) = __$NearbyPersonCopyWithImpl;
@override @useResult
$Res call({
 String intentId, String userId, String firstName, IntentMode mode, DeliveryPlatform platform, bool samePlatform, String itemName, int amountInr, int distanceM, int ratingUp, int ratingDown, DateTime createdAt, DateTime expiresAt, String? photoUrl, AvatarColorId? avatarColor, int? cartValueInr, int? freeDeliveryGapInr, String? landmark, String? circleName
});




}
/// @nodoc
class __$NearbyPersonCopyWithImpl<$Res>
    implements _$NearbyPersonCopyWith<$Res> {
  __$NearbyPersonCopyWithImpl(this._self, this._then);

  final _NearbyPerson _self;
  final $Res Function(_NearbyPerson) _then;

/// Create a copy of NearbyPerson
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? intentId = null,Object? userId = null,Object? firstName = null,Object? mode = null,Object? platform = null,Object? samePlatform = null,Object? itemName = null,Object? amountInr = null,Object? distanceM = null,Object? ratingUp = null,Object? ratingDown = null,Object? createdAt = null,Object? expiresAt = null,Object? photoUrl = freezed,Object? avatarColor = freezed,Object? cartValueInr = freezed,Object? freeDeliveryGapInr = freezed,Object? landmark = freezed,Object? circleName = freezed,}) {
  return _then(_NearbyPerson(
intentId: null == intentId ? _self.intentId : intentId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as IntentMode,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as DeliveryPlatform,samePlatform: null == samePlatform ? _self.samePlatform : samePlatform // ignore: cast_nullable_to_non_nullable
as bool,itemName: null == itemName ? _self.itemName : itemName // ignore: cast_nullable_to_non_nullable
as String,amountInr: null == amountInr ? _self.amountInr : amountInr // ignore: cast_nullable_to_non_nullable
as int,distanceM: null == distanceM ? _self.distanceM : distanceM // ignore: cast_nullable_to_non_nullable
as int,ratingUp: null == ratingUp ? _self.ratingUp : ratingUp // ignore: cast_nullable_to_non_nullable
as int,ratingDown: null == ratingDown ? _self.ratingDown : ratingDown // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,avatarColor: freezed == avatarColor ? _self.avatarColor : avatarColor // ignore: cast_nullable_to_non_nullable
as AvatarColorId?,cartValueInr: freezed == cartValueInr ? _self.cartValueInr : cartValueInr // ignore: cast_nullable_to_non_nullable
as int?,freeDeliveryGapInr: freezed == freeDeliveryGapInr ? _self.freeDeliveryGapInr : freeDeliveryGapInr // ignore: cast_nullable_to_non_nullable
as int?,landmark: freezed == landmark ? _self.landmark : landmark // ignore: cast_nullable_to_non_nullable
as String?,circleName: freezed == circleName ? _self.circleName : circleName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on

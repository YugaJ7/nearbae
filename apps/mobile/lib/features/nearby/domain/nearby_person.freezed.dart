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

 NearbyEntryKind get kind; String get intentId; DeliveryPlatform get platform; int get cartValueInr; int get freeDeliveryGapInr; bool get closesMyGap; int get distanceM; DateTime get createdAt; DateTime get expiresAt; String? get userId; String get firstName; int get ratingUp; int get ratingDown; String? get photoUrl; AvatarColorId? get avatarColor; String? get landmark; String? get circleName; String? get groupId; int? get memberCount; List<String> get memberFirstNames; bool get hasHost;
/// Create a copy of NearbyPerson
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NearbyPersonCopyWith<NearbyPerson> get copyWith => _$NearbyPersonCopyWithImpl<NearbyPerson>(this as NearbyPerson, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NearbyPerson;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NearbyPerson&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.intentId, _this.intentId) || other.intentId == _this.intentId)&&(identical(other.platform, _this.platform) || other.platform == _this.platform)&&(identical(other.cartValueInr, _this.cartValueInr) || other.cartValueInr == _this.cartValueInr)&&(identical(other.freeDeliveryGapInr, _this.freeDeliveryGapInr) || other.freeDeliveryGapInr == _this.freeDeliveryGapInr)&&(identical(other.closesMyGap, _this.closesMyGap) || other.closesMyGap == _this.closesMyGap)&&(identical(other.distanceM, _this.distanceM) || other.distanceM == _this.distanceM)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.ratingUp, _this.ratingUp) || other.ratingUp == _this.ratingUp)&&(identical(other.ratingDown, _this.ratingDown) || other.ratingDown == _this.ratingDown)&&(identical(other.photoUrl, _this.photoUrl) || other.photoUrl == _this.photoUrl)&&(identical(other.avatarColor, _this.avatarColor) || other.avatarColor == _this.avatarColor)&&(identical(other.landmark, _this.landmark) || other.landmark == _this.landmark)&&(identical(other.circleName, _this.circleName) || other.circleName == _this.circleName)&&(identical(other.groupId, _this.groupId) || other.groupId == _this.groupId)&&(identical(other.memberCount, _this.memberCount) || other.memberCount == _this.memberCount)&&const DeepCollectionEquality().equals(other.memberFirstNames, _this.memberFirstNames)&&(identical(other.hasHost, _this.hasHost) || other.hasHost == _this.hasHost));
}


@override
int get hashCode {
  final _this = this as NearbyPerson;
  return Object.hashAll([runtimeType,_this.kind,_this.intentId,_this.platform,_this.cartValueInr,_this.freeDeliveryGapInr,_this.closesMyGap,_this.distanceM,_this.createdAt,_this.expiresAt,_this.userId,_this.firstName,_this.ratingUp,_this.ratingDown,_this.photoUrl,_this.avatarColor,_this.landmark,_this.circleName,_this.groupId,_this.memberCount,const DeepCollectionEquality().hash(_this.memberFirstNames),_this.hasHost]);
}

@override
String toString() {
  final _this = this as NearbyPerson;
  return 'NearbyPerson(kind: ${_this.kind}, intentId: ${_this.intentId}, platform: ${_this.platform}, cartValueInr: ${_this.cartValueInr}, freeDeliveryGapInr: ${_this.freeDeliveryGapInr}, closesMyGap: ${_this.closesMyGap}, distanceM: ${_this.distanceM}, createdAt: ${_this.createdAt}, expiresAt: ${_this.expiresAt}, userId: ${_this.userId}, firstName: ${_this.firstName}, ratingUp: ${_this.ratingUp}, ratingDown: ${_this.ratingDown}, photoUrl: ${_this.photoUrl}, avatarColor: ${_this.avatarColor}, landmark: ${_this.landmark}, circleName: ${_this.circleName}, groupId: ${_this.groupId}, memberCount: ${_this.memberCount}, memberFirstNames: ${_this.memberFirstNames}, hasHost: ${_this.hasHost})';
}


}

/// @nodoc
abstract mixin class $NearbyPersonCopyWith<$Res>  {
  factory $NearbyPersonCopyWith(NearbyPerson value, $Res Function(NearbyPerson) _then) = _$NearbyPersonCopyWithImpl;
@useResult
$Res call({
 NearbyEntryKind kind, String intentId, DeliveryPlatform platform, int cartValueInr, int freeDeliveryGapInr, bool closesMyGap, int distanceM, DateTime createdAt, DateTime expiresAt, String? userId, String firstName, int ratingUp, int ratingDown, String? photoUrl, AvatarColorId? avatarColor, String? landmark, String? circleName, String? groupId, int? memberCount, List<String> memberFirstNames, bool hasHost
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
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? intentId = null,Object? platform = null,Object? cartValueInr = null,Object? freeDeliveryGapInr = null,Object? closesMyGap = null,Object? distanceM = null,Object? createdAt = null,Object? expiresAt = null,Object? userId = freezed,Object? firstName = null,Object? ratingUp = null,Object? ratingDown = null,Object? photoUrl = freezed,Object? avatarColor = freezed,Object? landmark = freezed,Object? circleName = freezed,Object? groupId = freezed,Object? memberCount = freezed,Object? memberFirstNames = null,Object? hasHost = null,}) {
  return _then(NearbyPerson(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as NearbyEntryKind,intentId: null == intentId ? _self.intentId : intentId // ignore: cast_nullable_to_non_nullable
as String,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as DeliveryPlatform,cartValueInr: null == cartValueInr ? _self.cartValueInr : cartValueInr // ignore: cast_nullable_to_non_nullable
as int,freeDeliveryGapInr: null == freeDeliveryGapInr ? _self.freeDeliveryGapInr : freeDeliveryGapInr // ignore: cast_nullable_to_non_nullable
as int,closesMyGap: null == closesMyGap ? _self.closesMyGap : closesMyGap // ignore: cast_nullable_to_non_nullable
as bool,distanceM: null == distanceM ? _self.distanceM : distanceM // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,ratingUp: null == ratingUp ? _self.ratingUp : ratingUp // ignore: cast_nullable_to_non_nullable
as int,ratingDown: null == ratingDown ? _self.ratingDown : ratingDown // ignore: cast_nullable_to_non_nullable
as int,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,avatarColor: freezed == avatarColor ? _self.avatarColor : avatarColor // ignore: cast_nullable_to_non_nullable
as AvatarColorId?,landmark: freezed == landmark ? _self.landmark : landmark // ignore: cast_nullable_to_non_nullable
as String?,circleName: freezed == circleName ? _self.circleName : circleName // ignore: cast_nullable_to_non_nullable
as String?,groupId: freezed == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String?,memberCount: freezed == memberCount ? _self.memberCount : memberCount // ignore: cast_nullable_to_non_nullable
as int?,memberFirstNames: null == memberFirstNames ? _self.memberFirstNames : memberFirstNames // ignore: cast_nullable_to_non_nullable
as List<String>,hasHost: null == hasHost ? _self.hasHost : hasHost // ignore: cast_nullable_to_non_nullable
as bool,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( NearbyEntryKind kind,  String intentId,  DeliveryPlatform platform,  int cartValueInr,  int freeDeliveryGapInr,  bool closesMyGap,  int distanceM,  DateTime createdAt,  DateTime expiresAt,  String? userId,  String firstName,  int ratingUp,  int ratingDown,  String? photoUrl,  AvatarColorId? avatarColor,  String? landmark,  String? circleName,  String? groupId,  int? memberCount,  List<String> memberFirstNames,  bool hasHost)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NearbyPerson() when $default != null:
return $default(_that.kind,_that.intentId,_that.platform,_that.cartValueInr,_that.freeDeliveryGapInr,_that.closesMyGap,_that.distanceM,_that.createdAt,_that.expiresAt,_that.userId,_that.firstName,_that.ratingUp,_that.ratingDown,_that.photoUrl,_that.avatarColor,_that.landmark,_that.circleName,_that.groupId,_that.memberCount,_that.memberFirstNames,_that.hasHost);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( NearbyEntryKind kind,  String intentId,  DeliveryPlatform platform,  int cartValueInr,  int freeDeliveryGapInr,  bool closesMyGap,  int distanceM,  DateTime createdAt,  DateTime expiresAt,  String? userId,  String firstName,  int ratingUp,  int ratingDown,  String? photoUrl,  AvatarColorId? avatarColor,  String? landmark,  String? circleName,  String? groupId,  int? memberCount,  List<String> memberFirstNames,  bool hasHost)  $default,) {final _that = this;
switch (_that) {
case _NearbyPerson():
return $default(_that.kind,_that.intentId,_that.platform,_that.cartValueInr,_that.freeDeliveryGapInr,_that.closesMyGap,_that.distanceM,_that.createdAt,_that.expiresAt,_that.userId,_that.firstName,_that.ratingUp,_that.ratingDown,_that.photoUrl,_that.avatarColor,_that.landmark,_that.circleName,_that.groupId,_that.memberCount,_that.memberFirstNames,_that.hasHost);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( NearbyEntryKind kind,  String intentId,  DeliveryPlatform platform,  int cartValueInr,  int freeDeliveryGapInr,  bool closesMyGap,  int distanceM,  DateTime createdAt,  DateTime expiresAt,  String? userId,  String firstName,  int ratingUp,  int ratingDown,  String? photoUrl,  AvatarColorId? avatarColor,  String? landmark,  String? circleName,  String? groupId,  int? memberCount,  List<String> memberFirstNames,  bool hasHost)?  $default,) {final _that = this;
switch (_that) {
case _NearbyPerson() when $default != null:
return $default(_that.kind,_that.intentId,_that.platform,_that.cartValueInr,_that.freeDeliveryGapInr,_that.closesMyGap,_that.distanceM,_that.createdAt,_that.expiresAt,_that.userId,_that.firstName,_that.ratingUp,_that.ratingDown,_that.photoUrl,_that.avatarColor,_that.landmark,_that.circleName,_that.groupId,_that.memberCount,_that.memberFirstNames,_that.hasHost);case _:
  return null;

}
}

}

/// @nodoc


class _NearbyPerson implements NearbyPerson {
  const _NearbyPerson({required this.kind, required this.intentId, required this.platform, required this.cartValueInr, required this.freeDeliveryGapInr, required this.closesMyGap, required this.distanceM, required this.createdAt, required this.expiresAt, this.userId, this.firstName = '', this.ratingUp = 0, this.ratingDown = 0, this.photoUrl, this.avatarColor, this.landmark, this.circleName, this.groupId, this.memberCount,  List<String> memberFirstNames = const <String>[], this.hasHost = false}): _memberFirstNames = memberFirstNames;
  

@override final  NearbyEntryKind kind;
@override final  String intentId;
@override final  DeliveryPlatform platform;
@override final  int cartValueInr;
@override final  int freeDeliveryGapInr;
@override final  bool closesMyGap;
@override final  int distanceM;
@override final  DateTime createdAt;
@override final  DateTime expiresAt;
@override final  String? userId;
@override@JsonKey() final  String firstName;
@override@JsonKey() final  int ratingUp;
@override@JsonKey() final  int ratingDown;
@override final  String? photoUrl;
@override final  AvatarColorId? avatarColor;
@override final  String? landmark;
@override final  String? circleName;
@override final  String? groupId;
@override final  int? memberCount;
 final  List<String> _memberFirstNames;
@override@JsonKey() List<String> get memberFirstNames {
  if (_memberFirstNames is EqualUnmodifiableListView) return _memberFirstNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_memberFirstNames);
}

@override@JsonKey() final  bool hasHost;

/// Create a copy of NearbyPerson
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NearbyPersonCopyWith<_NearbyPerson> get copyWith => __$NearbyPersonCopyWithImpl<_NearbyPerson>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NearbyPerson&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.intentId, intentId) || other.intentId == intentId)&&(identical(other.platform, platform) || other.platform == platform)&&(identical(other.cartValueInr, cartValueInr) || other.cartValueInr == cartValueInr)&&(identical(other.freeDeliveryGapInr, freeDeliveryGapInr) || other.freeDeliveryGapInr == freeDeliveryGapInr)&&(identical(other.closesMyGap, closesMyGap) || other.closesMyGap == closesMyGap)&&(identical(other.distanceM, distanceM) || other.distanceM == distanceM)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.ratingUp, ratingUp) || other.ratingUp == ratingUp)&&(identical(other.ratingDown, ratingDown) || other.ratingDown == ratingDown)&&(identical(other.photoUrl, photoUrl) || other.photoUrl == photoUrl)&&(identical(other.avatarColor, avatarColor) || other.avatarColor == avatarColor)&&(identical(other.landmark, landmark) || other.landmark == landmark)&&(identical(other.circleName, circleName) || other.circleName == circleName)&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.memberCount, memberCount) || other.memberCount == memberCount)&&const DeepCollectionEquality().equals(other.memberFirstNames, _memberFirstNames)&&(identical(other.hasHost, hasHost) || other.hasHost == hasHost));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,kind,intentId,platform,cartValueInr,freeDeliveryGapInr,closesMyGap,distanceM,createdAt,expiresAt,userId,firstName,ratingUp,ratingDown,photoUrl,avatarColor,landmark,circleName,groupId,memberCount,const DeepCollectionEquality().hash(_memberFirstNames),hasHost]);
}

@override
String toString() {
    return 'NearbyPerson(kind: $kind, intentId: $intentId, platform: $platform, cartValueInr: $cartValueInr, freeDeliveryGapInr: $freeDeliveryGapInr, closesMyGap: $closesMyGap, distanceM: $distanceM, createdAt: $createdAt, expiresAt: $expiresAt, userId: $userId, firstName: $firstName, ratingUp: $ratingUp, ratingDown: $ratingDown, photoUrl: $photoUrl, avatarColor: $avatarColor, landmark: $landmark, circleName: $circleName, groupId: $groupId, memberCount: $memberCount, memberFirstNames: $memberFirstNames, hasHost: $hasHost)';
}


}

/// @nodoc
abstract mixin class _$NearbyPersonCopyWith<$Res> implements $NearbyPersonCopyWith<$Res> {
  factory _$NearbyPersonCopyWith(_NearbyPerson value, $Res Function(_NearbyPerson) _then) = __$NearbyPersonCopyWithImpl;
@override @useResult
$Res call({
 NearbyEntryKind kind, String intentId, DeliveryPlatform platform, int cartValueInr, int freeDeliveryGapInr, bool closesMyGap, int distanceM, DateTime createdAt, DateTime expiresAt, String? userId, String firstName, int ratingUp, int ratingDown, String? photoUrl, AvatarColorId? avatarColor, String? landmark, String? circleName, String? groupId, int? memberCount, List<String> memberFirstNames, bool hasHost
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
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? intentId = null,Object? platform = null,Object? cartValueInr = null,Object? freeDeliveryGapInr = null,Object? closesMyGap = null,Object? distanceM = null,Object? createdAt = null,Object? expiresAt = null,Object? userId = freezed,Object? firstName = null,Object? ratingUp = null,Object? ratingDown = null,Object? photoUrl = freezed,Object? avatarColor = freezed,Object? landmark = freezed,Object? circleName = freezed,Object? groupId = freezed,Object? memberCount = freezed,Object? memberFirstNames = null,Object? hasHost = null,}) {
  return _then(_NearbyPerson(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as NearbyEntryKind,intentId: null == intentId ? _self.intentId : intentId // ignore: cast_nullable_to_non_nullable
as String,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as DeliveryPlatform,cartValueInr: null == cartValueInr ? _self.cartValueInr : cartValueInr // ignore: cast_nullable_to_non_nullable
as int,freeDeliveryGapInr: null == freeDeliveryGapInr ? _self.freeDeliveryGapInr : freeDeliveryGapInr // ignore: cast_nullable_to_non_nullable
as int,closesMyGap: null == closesMyGap ? _self.closesMyGap : closesMyGap // ignore: cast_nullable_to_non_nullable
as bool,distanceM: null == distanceM ? _self.distanceM : distanceM // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,userId: freezed == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String?,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,ratingUp: null == ratingUp ? _self.ratingUp : ratingUp // ignore: cast_nullable_to_non_nullable
as int,ratingDown: null == ratingDown ? _self.ratingDown : ratingDown // ignore: cast_nullable_to_non_nullable
as int,photoUrl: freezed == photoUrl ? _self.photoUrl : photoUrl // ignore: cast_nullable_to_non_nullable
as String?,avatarColor: freezed == avatarColor ? _self.avatarColor : avatarColor // ignore: cast_nullable_to_non_nullable
as AvatarColorId?,landmark: freezed == landmark ? _self.landmark : landmark // ignore: cast_nullable_to_non_nullable
as String?,circleName: freezed == circleName ? _self.circleName : circleName // ignore: cast_nullable_to_non_nullable
as String?,groupId: freezed == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String?,memberCount: freezed == memberCount ? _self.memberCount : memberCount // ignore: cast_nullable_to_non_nullable
as int?,memberFirstNames: null == memberFirstNames ? _self._memberFirstNames : memberFirstNames // ignore: cast_nullable_to_non_nullable
as List<String>,hasHost: null == hasHost ? _self.hasHost : hasHost // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on

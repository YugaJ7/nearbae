// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'match_group.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MatchMember {

 String get userId; String get firstName; int get ratingUp; int get ratingDown; int get shareInr; bool get isActive; AvatarColorId? get avatarColor; String? get verifiedCircleName;
/// Create a copy of MatchMember
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchMemberCopyWith<MatchMember> get copyWith => _$MatchMemberCopyWithImpl<MatchMember>(this as MatchMember, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MatchMember;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchMember&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.firstName, _this.firstName) || other.firstName == _this.firstName)&&(identical(other.ratingUp, _this.ratingUp) || other.ratingUp == _this.ratingUp)&&(identical(other.ratingDown, _this.ratingDown) || other.ratingDown == _this.ratingDown)&&(identical(other.shareInr, _this.shareInr) || other.shareInr == _this.shareInr)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive)&&(identical(other.avatarColor, _this.avatarColor) || other.avatarColor == _this.avatarColor)&&(identical(other.verifiedCircleName, _this.verifiedCircleName) || other.verifiedCircleName == _this.verifiedCircleName));
}


@override
int get hashCode {
  final _this = this as MatchMember;
  return Object.hash(runtimeType,_this.userId,_this.firstName,_this.ratingUp,_this.ratingDown,_this.shareInr,_this.isActive,_this.avatarColor,_this.verifiedCircleName);
}

@override
String toString() {
  final _this = this as MatchMember;
  return 'MatchMember(userId: ${_this.userId}, firstName: ${_this.firstName}, ratingUp: ${_this.ratingUp}, ratingDown: ${_this.ratingDown}, shareInr: ${_this.shareInr}, isActive: ${_this.isActive}, avatarColor: ${_this.avatarColor}, verifiedCircleName: ${_this.verifiedCircleName})';
}


}

/// @nodoc
abstract mixin class $MatchMemberCopyWith<$Res>  {
  factory $MatchMemberCopyWith(MatchMember value, $Res Function(MatchMember) _then) = _$MatchMemberCopyWithImpl;
@useResult
$Res call({
 String userId, String firstName, int ratingUp, int ratingDown, int shareInr, bool isActive, AvatarColorId? avatarColor, String? verifiedCircleName
});




}
/// @nodoc
class _$MatchMemberCopyWithImpl<$Res>
    implements $MatchMemberCopyWith<$Res> {
  _$MatchMemberCopyWithImpl(this._self, this._then);

  final MatchMember _self;
  final $Res Function(MatchMember) _then;

/// Create a copy of MatchMember
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? firstName = null,Object? ratingUp = null,Object? ratingDown = null,Object? shareInr = null,Object? isActive = null,Object? avatarColor = freezed,Object? verifiedCircleName = freezed,}) {
  return _then(MatchMember(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,ratingUp: null == ratingUp ? _self.ratingUp : ratingUp // ignore: cast_nullable_to_non_nullable
as int,ratingDown: null == ratingDown ? _self.ratingDown : ratingDown // ignore: cast_nullable_to_non_nullable
as int,shareInr: null == shareInr ? _self.shareInr : shareInr // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,avatarColor: freezed == avatarColor ? _self.avatarColor : avatarColor // ignore: cast_nullable_to_non_nullable
as AvatarColorId?,verifiedCircleName: freezed == verifiedCircleName ? _self.verifiedCircleName : verifiedCircleName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MatchMember].
extension MatchMemberPatterns on MatchMember {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MatchMember value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MatchMember() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MatchMember value)  $default,){
final _that = this;
switch (_that) {
case _MatchMember():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MatchMember value)?  $default,){
final _that = this;
switch (_that) {
case _MatchMember() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String firstName,  int ratingUp,  int ratingDown,  int shareInr,  bool isActive,  AvatarColorId? avatarColor,  String? verifiedCircleName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MatchMember() when $default != null:
return $default(_that.userId,_that.firstName,_that.ratingUp,_that.ratingDown,_that.shareInr,_that.isActive,_that.avatarColor,_that.verifiedCircleName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String firstName,  int ratingUp,  int ratingDown,  int shareInr,  bool isActive,  AvatarColorId? avatarColor,  String? verifiedCircleName)  $default,) {final _that = this;
switch (_that) {
case _MatchMember():
return $default(_that.userId,_that.firstName,_that.ratingUp,_that.ratingDown,_that.shareInr,_that.isActive,_that.avatarColor,_that.verifiedCircleName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String firstName,  int ratingUp,  int ratingDown,  int shareInr,  bool isActive,  AvatarColorId? avatarColor,  String? verifiedCircleName)?  $default,) {final _that = this;
switch (_that) {
case _MatchMember() when $default != null:
return $default(_that.userId,_that.firstName,_that.ratingUp,_that.ratingDown,_that.shareInr,_that.isActive,_that.avatarColor,_that.verifiedCircleName);case _:
  return null;

}
}

}

/// @nodoc


class _MatchMember implements MatchMember {
  const _MatchMember({required this.userId, required this.firstName, required this.ratingUp, required this.ratingDown, required this.shareInr, required this.isActive, this.avatarColor, this.verifiedCircleName});
  

@override final  String userId;
@override final  String firstName;
@override final  int ratingUp;
@override final  int ratingDown;
@override final  int shareInr;
@override final  bool isActive;
@override final  AvatarColorId? avatarColor;
@override final  String? verifiedCircleName;

/// Create a copy of MatchMember
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MatchMemberCopyWith<_MatchMember> get copyWith => __$MatchMemberCopyWithImpl<_MatchMember>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MatchMember&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.firstName, firstName) || other.firstName == firstName)&&(identical(other.ratingUp, ratingUp) || other.ratingUp == ratingUp)&&(identical(other.ratingDown, ratingDown) || other.ratingDown == ratingDown)&&(identical(other.shareInr, shareInr) || other.shareInr == shareInr)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.avatarColor, avatarColor) || other.avatarColor == avatarColor)&&(identical(other.verifiedCircleName, verifiedCircleName) || other.verifiedCircleName == verifiedCircleName));
}


@override
int get hashCode {
    return Object.hash(runtimeType,userId,firstName,ratingUp,ratingDown,shareInr,isActive,avatarColor,verifiedCircleName);
}

@override
String toString() {
    return 'MatchMember(userId: $userId, firstName: $firstName, ratingUp: $ratingUp, ratingDown: $ratingDown, shareInr: $shareInr, isActive: $isActive, avatarColor: $avatarColor, verifiedCircleName: $verifiedCircleName)';
}


}

/// @nodoc
abstract mixin class _$MatchMemberCopyWith<$Res> implements $MatchMemberCopyWith<$Res> {
  factory _$MatchMemberCopyWith(_MatchMember value, $Res Function(_MatchMember) _then) = __$MatchMemberCopyWithImpl;
@override @useResult
$Res call({
 String userId, String firstName, int ratingUp, int ratingDown, int shareInr, bool isActive, AvatarColorId? avatarColor, String? verifiedCircleName
});




}
/// @nodoc
class __$MatchMemberCopyWithImpl<$Res>
    implements _$MatchMemberCopyWith<$Res> {
  __$MatchMemberCopyWithImpl(this._self, this._then);

  final _MatchMember _self;
  final $Res Function(_MatchMember) _then;

/// Create a copy of MatchMember
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? firstName = null,Object? ratingUp = null,Object? ratingDown = null,Object? shareInr = null,Object? isActive = null,Object? avatarColor = freezed,Object? verifiedCircleName = freezed,}) {
  return _then(_MatchMember(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,firstName: null == firstName ? _self.firstName : firstName // ignore: cast_nullable_to_non_nullable
as String,ratingUp: null == ratingUp ? _self.ratingUp : ratingUp // ignore: cast_nullable_to_non_nullable
as int,ratingDown: null == ratingDown ? _self.ratingDown : ratingDown // ignore: cast_nullable_to_non_nullable
as int,shareInr: null == shareInr ? _self.shareInr : shareInr // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,avatarColor: freezed == avatarColor ? _self.avatarColor : avatarColor // ignore: cast_nullable_to_non_nullable
as AvatarColorId?,verifiedCircleName: freezed == verifiedCircleName ? _self.verifiedCircleName : verifiedCircleName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$MatchGroup {

 String get id; DeliveryPlatform get platform; List<MatchMember> get members;
/// Create a copy of MatchGroup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchGroupCopyWith<MatchGroup> get copyWith => _$MatchGroupCopyWithImpl<MatchGroup>(this as MatchGroup, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MatchGroup;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchGroup&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.platform, _this.platform) || other.platform == _this.platform)&&const DeepCollectionEquality().equals(other.members, _this.members));
}


@override
int get hashCode {
  final _this = this as MatchGroup;
  return Object.hash(runtimeType,_this.id,_this.platform,const DeepCollectionEquality().hash(_this.members));
}

@override
String toString() {
  final _this = this as MatchGroup;
  return 'MatchGroup(id: ${_this.id}, platform: ${_this.platform}, members: ${_this.members})';
}


}

/// @nodoc
abstract mixin class $MatchGroupCopyWith<$Res>  {
  factory $MatchGroupCopyWith(MatchGroup value, $Res Function(MatchGroup) _then) = _$MatchGroupCopyWithImpl;
@useResult
$Res call({
 String id, DeliveryPlatform platform, List<MatchMember> members
});




}
/// @nodoc
class _$MatchGroupCopyWithImpl<$Res>
    implements $MatchGroupCopyWith<$Res> {
  _$MatchGroupCopyWithImpl(this._self, this._then);

  final MatchGroup _self;
  final $Res Function(MatchGroup) _then;

/// Create a copy of MatchGroup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? platform = null,Object? members = null,}) {
  return _then(MatchGroup(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as DeliveryPlatform,members: null == members ? _self.members : members // ignore: cast_nullable_to_non_nullable
as List<MatchMember>,
  ));
}

}


/// Adds pattern-matching-related methods to [MatchGroup].
extension MatchGroupPatterns on MatchGroup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MatchGroup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MatchGroup() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MatchGroup value)  $default,){
final _that = this;
switch (_that) {
case _MatchGroup():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MatchGroup value)?  $default,){
final _that = this;
switch (_that) {
case _MatchGroup() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  DeliveryPlatform platform,  List<MatchMember> members)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MatchGroup() when $default != null:
return $default(_that.id,_that.platform,_that.members);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  DeliveryPlatform platform,  List<MatchMember> members)  $default,) {final _that = this;
switch (_that) {
case _MatchGroup():
return $default(_that.id,_that.platform,_that.members);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  DeliveryPlatform platform,  List<MatchMember> members)?  $default,) {final _that = this;
switch (_that) {
case _MatchGroup() when $default != null:
return $default(_that.id,_that.platform,_that.members);case _:
  return null;

}
}

}

/// @nodoc


class _MatchGroup implements MatchGroup {
  const _MatchGroup({required this.id, required this.platform, required  List<MatchMember> members}): _members = members;
  

@override final  String id;
@override final  DeliveryPlatform platform;
 final  List<MatchMember> _members;
@override List<MatchMember> get members {
  if (_members is EqualUnmodifiableListView) return _members;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_members);
}


/// Create a copy of MatchGroup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MatchGroupCopyWith<_MatchGroup> get copyWith => __$MatchGroupCopyWithImpl<_MatchGroup>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MatchGroup&&(identical(other.id, id) || other.id == id)&&(identical(other.platform, platform) || other.platform == platform)&&const DeepCollectionEquality().equals(other.members, _members));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,platform,const DeepCollectionEquality().hash(_members));
}

@override
String toString() {
    return 'MatchGroup(id: $id, platform: $platform, members: $members)';
}


}

/// @nodoc
abstract mixin class _$MatchGroupCopyWith<$Res> implements $MatchGroupCopyWith<$Res> {
  factory _$MatchGroupCopyWith(_MatchGroup value, $Res Function(_MatchGroup) _then) = __$MatchGroupCopyWithImpl;
@override @useResult
$Res call({
 String id, DeliveryPlatform platform, List<MatchMember> members
});




}
/// @nodoc
class __$MatchGroupCopyWithImpl<$Res>
    implements _$MatchGroupCopyWith<$Res> {
  __$MatchGroupCopyWithImpl(this._self, this._then);

  final _MatchGroup _self;
  final $Res Function(_MatchGroup) _then;

/// Create a copy of MatchGroup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? platform = null,Object? members = null,}) {
  return _then(_MatchGroup(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as DeliveryPlatform,members: null == members ? _self._members : members // ignore: cast_nullable_to_non_nullable
as List<MatchMember>,
  ));
}


}

// dart format on

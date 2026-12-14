// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'circle.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Circle {

 String get id; String get name; CircleType get type; String get city; bool get womenOnly; int get memberCount; bool get isMember; String? get landmark; int? get approxDistanceM; bool get joinByEmail;
/// Create a copy of Circle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CircleCopyWith<Circle> get copyWith => _$CircleCopyWithImpl<Circle>(this as Circle, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Circle;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Circle&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.womenOnly, _this.womenOnly) || other.womenOnly == _this.womenOnly)&&(identical(other.memberCount, _this.memberCount) || other.memberCount == _this.memberCount)&&(identical(other.isMember, _this.isMember) || other.isMember == _this.isMember)&&(identical(other.landmark, _this.landmark) || other.landmark == _this.landmark)&&(identical(other.approxDistanceM, _this.approxDistanceM) || other.approxDistanceM == _this.approxDistanceM)&&(identical(other.joinByEmail, _this.joinByEmail) || other.joinByEmail == _this.joinByEmail));
}


@override
int get hashCode {
  final _this = this as Circle;
  return Object.hash(runtimeType,_this.id,_this.name,_this.type,_this.city,_this.womenOnly,_this.memberCount,_this.isMember,_this.landmark,_this.approxDistanceM,_this.joinByEmail);
}

@override
String toString() {
  final _this = this as Circle;
  return 'Circle(id: ${_this.id}, name: ${_this.name}, type: ${_this.type}, city: ${_this.city}, womenOnly: ${_this.womenOnly}, memberCount: ${_this.memberCount}, isMember: ${_this.isMember}, landmark: ${_this.landmark}, approxDistanceM: ${_this.approxDistanceM}, joinByEmail: ${_this.joinByEmail})';
}


}

/// @nodoc
abstract mixin class $CircleCopyWith<$Res>  {
  factory $CircleCopyWith(Circle value, $Res Function(Circle) _then) = _$CircleCopyWithImpl;
@useResult
$Res call({
 String id, String name, CircleType type, String city, bool womenOnly, int memberCount, bool isMember, String? landmark, int? approxDistanceM, bool joinByEmail
});




}
/// @nodoc
class _$CircleCopyWithImpl<$Res>
    implements $CircleCopyWith<$Res> {
  _$CircleCopyWithImpl(this._self, this._then);

  final Circle _self;
  final $Res Function(Circle) _then;

/// Create a copy of Circle
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? type = null,Object? city = null,Object? womenOnly = null,Object? memberCount = null,Object? isMember = null,Object? landmark = freezed,Object? approxDistanceM = freezed,Object? joinByEmail = null,}) {
  return _then(Circle(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as CircleType,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,womenOnly: null == womenOnly ? _self.womenOnly : womenOnly // ignore: cast_nullable_to_non_nullable
as bool,memberCount: null == memberCount ? _self.memberCount : memberCount // ignore: cast_nullable_to_non_nullable
as int,isMember: null == isMember ? _self.isMember : isMember // ignore: cast_nullable_to_non_nullable
as bool,landmark: freezed == landmark ? _self.landmark : landmark // ignore: cast_nullable_to_non_nullable
as String?,approxDistanceM: freezed == approxDistanceM ? _self.approxDistanceM : approxDistanceM // ignore: cast_nullable_to_non_nullable
as int?,joinByEmail: null == joinByEmail ? _self.joinByEmail : joinByEmail // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Circle].
extension CirclePatterns on Circle {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Circle value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Circle() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Circle value)  $default,){
final _that = this;
switch (_that) {
case _Circle():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Circle value)?  $default,){
final _that = this;
switch (_that) {
case _Circle() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  CircleType type,  String city,  bool womenOnly,  int memberCount,  bool isMember,  String? landmark,  int? approxDistanceM,  bool joinByEmail)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Circle() when $default != null:
return $default(_that.id,_that.name,_that.type,_that.city,_that.womenOnly,_that.memberCount,_that.isMember,_that.landmark,_that.approxDistanceM,_that.joinByEmail);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  CircleType type,  String city,  bool womenOnly,  int memberCount,  bool isMember,  String? landmark,  int? approxDistanceM,  bool joinByEmail)  $default,) {final _that = this;
switch (_that) {
case _Circle():
return $default(_that.id,_that.name,_that.type,_that.city,_that.womenOnly,_that.memberCount,_that.isMember,_that.landmark,_that.approxDistanceM,_that.joinByEmail);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  CircleType type,  String city,  bool womenOnly,  int memberCount,  bool isMember,  String? landmark,  int? approxDistanceM,  bool joinByEmail)?  $default,) {final _that = this;
switch (_that) {
case _Circle() when $default != null:
return $default(_that.id,_that.name,_that.type,_that.city,_that.womenOnly,_that.memberCount,_that.isMember,_that.landmark,_that.approxDistanceM,_that.joinByEmail);case _:
  return null;

}
}

}

/// @nodoc


class _Circle implements Circle {
  const _Circle({required this.id, required this.name, required this.type, required this.city, required this.womenOnly, required this.memberCount, required this.isMember, this.landmark, this.approxDistanceM, this.joinByEmail = false});
  

@override final  String id;
@override final  String name;
@override final  CircleType type;
@override final  String city;
@override final  bool womenOnly;
@override final  int memberCount;
@override final  bool isMember;
@override final  String? landmark;
@override final  int? approxDistanceM;
@override@JsonKey() final  bool joinByEmail;

/// Create a copy of Circle
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CircleCopyWith<_Circle> get copyWith => __$CircleCopyWithImpl<_Circle>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Circle&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.city, city) || other.city == city)&&(identical(other.womenOnly, womenOnly) || other.womenOnly == womenOnly)&&(identical(other.memberCount, memberCount) || other.memberCount == memberCount)&&(identical(other.isMember, isMember) || other.isMember == isMember)&&(identical(other.landmark, landmark) || other.landmark == landmark)&&(identical(other.approxDistanceM, approxDistanceM) || other.approxDistanceM == approxDistanceM)&&(identical(other.joinByEmail, joinByEmail) || other.joinByEmail == joinByEmail));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,type,city,womenOnly,memberCount,isMember,landmark,approxDistanceM,joinByEmail);
}

@override
String toString() {
    return 'Circle(id: $id, name: $name, type: $type, city: $city, womenOnly: $womenOnly, memberCount: $memberCount, isMember: $isMember, landmark: $landmark, approxDistanceM: $approxDistanceM, joinByEmail: $joinByEmail)';
}


}

/// @nodoc
abstract mixin class _$CircleCopyWith<$Res> implements $CircleCopyWith<$Res> {
  factory _$CircleCopyWith(_Circle value, $Res Function(_Circle) _then) = __$CircleCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, CircleType type, String city, bool womenOnly, int memberCount, bool isMember, String? landmark, int? approxDistanceM, bool joinByEmail
});




}
/// @nodoc
class __$CircleCopyWithImpl<$Res>
    implements _$CircleCopyWith<$Res> {
  __$CircleCopyWithImpl(this._self, this._then);

  final _Circle _self;
  final $Res Function(_Circle) _then;

/// Create a copy of Circle
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? type = null,Object? city = null,Object? womenOnly = null,Object? memberCount = null,Object? isMember = null,Object? landmark = freezed,Object? approxDistanceM = freezed,Object? joinByEmail = null,}) {
  return _then(_Circle(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as CircleType,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,womenOnly: null == womenOnly ? _self.womenOnly : womenOnly // ignore: cast_nullable_to_non_nullable
as bool,memberCount: null == memberCount ? _self.memberCount : memberCount // ignore: cast_nullable_to_non_nullable
as int,isMember: null == isMember ? _self.isMember : isMember // ignore: cast_nullable_to_non_nullable
as bool,landmark: freezed == landmark ? _self.landmark : landmark // ignore: cast_nullable_to_non_nullable
as String?,approxDistanceM: freezed == approxDistanceM ? _self.approxDistanceM : approxDistanceM // ignore: cast_nullable_to_non_nullable
as int?,joinByEmail: null == joinByEmail ? _self.joinByEmail : joinByEmail // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$MyCircle {

 Circle get circle; CircleRole get role; CircleVerifiedBy get verifiedBy; String? get inviteCode;
/// Create a copy of MyCircle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MyCircleCopyWith<MyCircle> get copyWith => _$MyCircleCopyWithImpl<MyCircle>(this as MyCircle, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MyCircle;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MyCircle&&(identical(other.circle, _this.circle) || other.circle == _this.circle)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.verifiedBy, _this.verifiedBy) || other.verifiedBy == _this.verifiedBy)&&(identical(other.inviteCode, _this.inviteCode) || other.inviteCode == _this.inviteCode));
}


@override
int get hashCode {
  final _this = this as MyCircle;
  return Object.hash(runtimeType,_this.circle,_this.role,_this.verifiedBy,_this.inviteCode);
}

@override
String toString() {
  final _this = this as MyCircle;
  return 'MyCircle(circle: ${_this.circle}, role: ${_this.role}, verifiedBy: ${_this.verifiedBy}, inviteCode: ${_this.inviteCode})';
}


}

/// @nodoc
abstract mixin class $MyCircleCopyWith<$Res>  {
  factory $MyCircleCopyWith(MyCircle value, $Res Function(MyCircle) _then) = _$MyCircleCopyWithImpl;
@useResult
$Res call({
 Circle circle, CircleRole role, CircleVerifiedBy verifiedBy, String? inviteCode
});


$CircleCopyWith<$Res> get circle;

}
/// @nodoc
class _$MyCircleCopyWithImpl<$Res>
    implements $MyCircleCopyWith<$Res> {
  _$MyCircleCopyWithImpl(this._self, this._then);

  final MyCircle _self;
  final $Res Function(MyCircle) _then;

/// Create a copy of MyCircle
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? circle = null,Object? role = null,Object? verifiedBy = null,Object? inviteCode = freezed,}) {
  return _then(MyCircle(
circle: null == circle ? _self.circle : circle // ignore: cast_nullable_to_non_nullable
as Circle,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as CircleRole,verifiedBy: null == verifiedBy ? _self.verifiedBy : verifiedBy // ignore: cast_nullable_to_non_nullable
as CircleVerifiedBy,inviteCode: freezed == inviteCode ? _self.inviteCode : inviteCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of MyCircle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CircleCopyWith<$Res> get circle {
  
  return $CircleCopyWith<$Res>(_self.circle, (value) {
    return _then(_self.copyWith(circle: value));
  });
}
}


/// Adds pattern-matching-related methods to [MyCircle].
extension MyCirclePatterns on MyCircle {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MyCircle value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MyCircle() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MyCircle value)  $default,){
final _that = this;
switch (_that) {
case _MyCircle():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MyCircle value)?  $default,){
final _that = this;
switch (_that) {
case _MyCircle() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Circle circle,  CircleRole role,  CircleVerifiedBy verifiedBy,  String? inviteCode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MyCircle() when $default != null:
return $default(_that.circle,_that.role,_that.verifiedBy,_that.inviteCode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Circle circle,  CircleRole role,  CircleVerifiedBy verifiedBy,  String? inviteCode)  $default,) {final _that = this;
switch (_that) {
case _MyCircle():
return $default(_that.circle,_that.role,_that.verifiedBy,_that.inviteCode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Circle circle,  CircleRole role,  CircleVerifiedBy verifiedBy,  String? inviteCode)?  $default,) {final _that = this;
switch (_that) {
case _MyCircle() when $default != null:
return $default(_that.circle,_that.role,_that.verifiedBy,_that.inviteCode);case _:
  return null;

}
}

}

/// @nodoc


class _MyCircle implements MyCircle {
  const _MyCircle({required this.circle, required this.role, required this.verifiedBy, this.inviteCode});
  

@override final  Circle circle;
@override final  CircleRole role;
@override final  CircleVerifiedBy verifiedBy;
@override final  String? inviteCode;

/// Create a copy of MyCircle
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MyCircleCopyWith<_MyCircle> get copyWith => __$MyCircleCopyWithImpl<_MyCircle>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyCircle&&(identical(other.circle, circle) || other.circle == circle)&&(identical(other.role, role) || other.role == role)&&(identical(other.verifiedBy, verifiedBy) || other.verifiedBy == verifiedBy)&&(identical(other.inviteCode, inviteCode) || other.inviteCode == inviteCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,circle,role,verifiedBy,inviteCode);
}

@override
String toString() {
    return 'MyCircle(circle: $circle, role: $role, verifiedBy: $verifiedBy, inviteCode: $inviteCode)';
}


}

/// @nodoc
abstract mixin class _$MyCircleCopyWith<$Res> implements $MyCircleCopyWith<$Res> {
  factory _$MyCircleCopyWith(_MyCircle value, $Res Function(_MyCircle) _then) = __$MyCircleCopyWithImpl;
@override @useResult
$Res call({
 Circle circle, CircleRole role, CircleVerifiedBy verifiedBy, String? inviteCode
});


@override $CircleCopyWith<$Res> get circle;

}
/// @nodoc
class __$MyCircleCopyWithImpl<$Res>
    implements _$MyCircleCopyWith<$Res> {
  __$MyCircleCopyWithImpl(this._self, this._then);

  final _MyCircle _self;
  final $Res Function(_MyCircle) _then;

/// Create a copy of MyCircle
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? circle = null,Object? role = null,Object? verifiedBy = null,Object? inviteCode = freezed,}) {
  return _then(_MyCircle(
circle: null == circle ? _self.circle : circle // ignore: cast_nullable_to_non_nullable
as Circle,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as CircleRole,verifiedBy: null == verifiedBy ? _self.verifiedBy : verifiedBy // ignore: cast_nullable_to_non_nullable
as CircleVerifiedBy,inviteCode: freezed == inviteCode ? _self.inviteCode : inviteCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of MyCircle
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CircleCopyWith<$Res> get circle {
  
  return $CircleCopyWith<$Res>(_self.circle, (value) {
    return _then(_self.copyWith(circle: value));
  });
}
}

/// @nodoc
mixin _$NewCircle {

 String get name; CircleType get type; String get city; bool get womenOnly; GeoPoint get point; String? get landmark;
/// Create a copy of NewCircle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NewCircleCopyWith<NewCircle> get copyWith => _$NewCircleCopyWithImpl<NewCircle>(this as NewCircle, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NewCircle;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NewCircle&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.womenOnly, _this.womenOnly) || other.womenOnly == _this.womenOnly)&&(identical(other.point, _this.point) || other.point == _this.point)&&(identical(other.landmark, _this.landmark) || other.landmark == _this.landmark));
}


@override
int get hashCode {
  final _this = this as NewCircle;
  return Object.hash(runtimeType,_this.name,_this.type,_this.city,_this.womenOnly,_this.point,_this.landmark);
}

@override
String toString() {
  final _this = this as NewCircle;
  return 'NewCircle(name: ${_this.name}, type: ${_this.type}, city: ${_this.city}, womenOnly: ${_this.womenOnly}, point: ${_this.point}, landmark: ${_this.landmark})';
}


}

/// @nodoc
abstract mixin class $NewCircleCopyWith<$Res>  {
  factory $NewCircleCopyWith(NewCircle value, $Res Function(NewCircle) _then) = _$NewCircleCopyWithImpl;
@useResult
$Res call({
 String name, CircleType type, String city, bool womenOnly, GeoPoint point, String? landmark
});




}
/// @nodoc
class _$NewCircleCopyWithImpl<$Res>
    implements $NewCircleCopyWith<$Res> {
  _$NewCircleCopyWithImpl(this._self, this._then);

  final NewCircle _self;
  final $Res Function(NewCircle) _then;

/// Create a copy of NewCircle
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? type = null,Object? city = null,Object? womenOnly = null,Object? point = null,Object? landmark = freezed,}) {
  return _then(NewCircle(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as CircleType,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,womenOnly: null == womenOnly ? _self.womenOnly : womenOnly // ignore: cast_nullable_to_non_nullable
as bool,point: null == point ? _self.point : point // ignore: cast_nullable_to_non_nullable
as GeoPoint,landmark: freezed == landmark ? _self.landmark : landmark // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [NewCircle].
extension NewCirclePatterns on NewCircle {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NewCircle value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NewCircle() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NewCircle value)  $default,){
final _that = this;
switch (_that) {
case _NewCircle():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NewCircle value)?  $default,){
final _that = this;
switch (_that) {
case _NewCircle() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  CircleType type,  String city,  bool womenOnly,  GeoPoint point,  String? landmark)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NewCircle() when $default != null:
return $default(_that.name,_that.type,_that.city,_that.womenOnly,_that.point,_that.landmark);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  CircleType type,  String city,  bool womenOnly,  GeoPoint point,  String? landmark)  $default,) {final _that = this;
switch (_that) {
case _NewCircle():
return $default(_that.name,_that.type,_that.city,_that.womenOnly,_that.point,_that.landmark);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  CircleType type,  String city,  bool womenOnly,  GeoPoint point,  String? landmark)?  $default,) {final _that = this;
switch (_that) {
case _NewCircle() when $default != null:
return $default(_that.name,_that.type,_that.city,_that.womenOnly,_that.point,_that.landmark);case _:
  return null;

}
}

}

/// @nodoc


class _NewCircle implements NewCircle {
  const _NewCircle({required this.name, required this.type, required this.city, required this.womenOnly, required this.point, this.landmark});
  

@override final  String name;
@override final  CircleType type;
@override final  String city;
@override final  bool womenOnly;
@override final  GeoPoint point;
@override final  String? landmark;

/// Create a copy of NewCircle
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NewCircleCopyWith<_NewCircle> get copyWith => __$NewCircleCopyWithImpl<_NewCircle>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NewCircle&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.city, city) || other.city == city)&&(identical(other.womenOnly, womenOnly) || other.womenOnly == womenOnly)&&(identical(other.point, point) || other.point == point)&&(identical(other.landmark, landmark) || other.landmark == landmark));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,type,city,womenOnly,point,landmark);
}

@override
String toString() {
    return 'NewCircle(name: $name, type: $type, city: $city, womenOnly: $womenOnly, point: $point, landmark: $landmark)';
}


}

/// @nodoc
abstract mixin class _$NewCircleCopyWith<$Res> implements $NewCircleCopyWith<$Res> {
  factory _$NewCircleCopyWith(_NewCircle value, $Res Function(_NewCircle) _then) = __$NewCircleCopyWithImpl;
@override @useResult
$Res call({
 String name, CircleType type, String city, bool womenOnly, GeoPoint point, String? landmark
});




}
/// @nodoc
class __$NewCircleCopyWithImpl<$Res>
    implements _$NewCircleCopyWith<$Res> {
  __$NewCircleCopyWithImpl(this._self, this._then);

  final _NewCircle _self;
  final $Res Function(_NewCircle) _then;

/// Create a copy of NewCircle
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? type = null,Object? city = null,Object? womenOnly = null,Object? point = null,Object? landmark = freezed,}) {
  return _then(_NewCircle(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as CircleType,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,womenOnly: null == womenOnly ? _self.womenOnly : womenOnly // ignore: cast_nullable_to_non_nullable
as bool,point: null == point ? _self.point : point // ignore: cast_nullable_to_non_nullable
as GeoPoint,landmark: freezed == landmark ? _self.landmark : landmark // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$InviteLink {

 String get code; String get url;
/// Create a copy of InviteLink
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InviteLinkCopyWith<InviteLink> get copyWith => _$InviteLinkCopyWithImpl<InviteLink>(this as InviteLink, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as InviteLink;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InviteLink&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.url, _this.url) || other.url == _this.url));
}


@override
int get hashCode {
  final _this = this as InviteLink;
  return Object.hash(runtimeType,_this.code,_this.url);
}

@override
String toString() {
  final _this = this as InviteLink;
  return 'InviteLink(code: ${_this.code}, url: ${_this.url})';
}


}

/// @nodoc
abstract mixin class $InviteLinkCopyWith<$Res>  {
  factory $InviteLinkCopyWith(InviteLink value, $Res Function(InviteLink) _then) = _$InviteLinkCopyWithImpl;
@useResult
$Res call({
 String code, String url
});




}
/// @nodoc
class _$InviteLinkCopyWithImpl<$Res>
    implements $InviteLinkCopyWith<$Res> {
  _$InviteLinkCopyWithImpl(this._self, this._then);

  final InviteLink _self;
  final $Res Function(InviteLink) _then;

/// Create a copy of InviteLink
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? url = null,}) {
  return _then(InviteLink(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [InviteLink].
extension InviteLinkPatterns on InviteLink {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InviteLink value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InviteLink() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InviteLink value)  $default,){
final _that = this;
switch (_that) {
case _InviteLink():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InviteLink value)?  $default,){
final _that = this;
switch (_that) {
case _InviteLink() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  String url)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InviteLink() when $default != null:
return $default(_that.code,_that.url);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  String url)  $default,) {final _that = this;
switch (_that) {
case _InviteLink():
return $default(_that.code,_that.url);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  String url)?  $default,) {final _that = this;
switch (_that) {
case _InviteLink() when $default != null:
return $default(_that.code,_that.url);case _:
  return null;

}
}

}

/// @nodoc


class _InviteLink implements InviteLink {
  const _InviteLink({required this.code, required this.url});
  

@override final  String code;
@override final  String url;

/// Create a copy of InviteLink
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InviteLinkCopyWith<_InviteLink> get copyWith => __$InviteLinkCopyWithImpl<_InviteLink>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InviteLink&&(identical(other.code, code) || other.code == code)&&(identical(other.url, url) || other.url == url));
}


@override
int get hashCode {
    return Object.hash(runtimeType,code,url);
}

@override
String toString() {
    return 'InviteLink(code: $code, url: $url)';
}


}

/// @nodoc
abstract mixin class _$InviteLinkCopyWith<$Res> implements $InviteLinkCopyWith<$Res> {
  factory _$InviteLinkCopyWith(_InviteLink value, $Res Function(_InviteLink) _then) = __$InviteLinkCopyWithImpl;
@override @useResult
$Res call({
 String code, String url
});




}
/// @nodoc
class __$InviteLinkCopyWithImpl<$Res>
    implements _$InviteLinkCopyWith<$Res> {
  __$InviteLinkCopyWithImpl(this._self, this._then);

  final _InviteLink _self;
  final $Res Function(_InviteLink) _then;

/// Create a copy of InviteLink
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? url = null,}) {
  return _then(_InviteLink(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,url: null == url ? _self.url : url // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on

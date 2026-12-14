// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'saved_location.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SavedLocation {

 GeoPoint get point; DateTime get savedAt; String? get landmark;
/// Create a copy of SavedLocation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SavedLocationCopyWith<SavedLocation> get copyWith => _$SavedLocationCopyWithImpl<SavedLocation>(this as SavedLocation, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SavedLocation;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedLocation&&(identical(other.point, _this.point) || other.point == _this.point)&&(identical(other.savedAt, _this.savedAt) || other.savedAt == _this.savedAt)&&(identical(other.landmark, _this.landmark) || other.landmark == _this.landmark));
}


@override
int get hashCode {
  final _this = this as SavedLocation;
  return Object.hash(runtimeType,_this.point,_this.savedAt,_this.landmark);
}

@override
String toString() {
  final _this = this as SavedLocation;
  return 'SavedLocation(point: ${_this.point}, savedAt: ${_this.savedAt}, landmark: ${_this.landmark})';
}


}

/// @nodoc
abstract mixin class $SavedLocationCopyWith<$Res>  {
  factory $SavedLocationCopyWith(SavedLocation value, $Res Function(SavedLocation) _then) = _$SavedLocationCopyWithImpl;
@useResult
$Res call({
 GeoPoint point, DateTime savedAt, String? landmark
});




}
/// @nodoc
class _$SavedLocationCopyWithImpl<$Res>
    implements $SavedLocationCopyWith<$Res> {
  _$SavedLocationCopyWithImpl(this._self, this._then);

  final SavedLocation _self;
  final $Res Function(SavedLocation) _then;

/// Create a copy of SavedLocation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? point = null,Object? savedAt = null,Object? landmark = freezed,}) {
  return _then(SavedLocation(
point: null == point ? _self.point : point // ignore: cast_nullable_to_non_nullable
as GeoPoint,savedAt: null == savedAt ? _self.savedAt : savedAt // ignore: cast_nullable_to_non_nullable
as DateTime,landmark: freezed == landmark ? _self.landmark : landmark // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SavedLocation].
extension SavedLocationPatterns on SavedLocation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SavedLocation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SavedLocation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SavedLocation value)  $default,){
final _that = this;
switch (_that) {
case _SavedLocation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SavedLocation value)?  $default,){
final _that = this;
switch (_that) {
case _SavedLocation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( GeoPoint point,  DateTime savedAt,  String? landmark)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SavedLocation() when $default != null:
return $default(_that.point,_that.savedAt,_that.landmark);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( GeoPoint point,  DateTime savedAt,  String? landmark)  $default,) {final _that = this;
switch (_that) {
case _SavedLocation():
return $default(_that.point,_that.savedAt,_that.landmark);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( GeoPoint point,  DateTime savedAt,  String? landmark)?  $default,) {final _that = this;
switch (_that) {
case _SavedLocation() when $default != null:
return $default(_that.point,_that.savedAt,_that.landmark);case _:
  return null;

}
}

}

/// @nodoc


class _SavedLocation extends SavedLocation {
  const _SavedLocation({required this.point, required this.savedAt, this.landmark}): super._();
  

@override final  GeoPoint point;
@override final  DateTime savedAt;
@override final  String? landmark;

/// Create a copy of SavedLocation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SavedLocationCopyWith<_SavedLocation> get copyWith => __$SavedLocationCopyWithImpl<_SavedLocation>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SavedLocation&&(identical(other.point, point) || other.point == point)&&(identical(other.savedAt, savedAt) || other.savedAt == savedAt)&&(identical(other.landmark, landmark) || other.landmark == landmark));
}


@override
int get hashCode {
    return Object.hash(runtimeType,point,savedAt,landmark);
}

@override
String toString() {
    return 'SavedLocation(point: $point, savedAt: $savedAt, landmark: $landmark)';
}


}

/// @nodoc
abstract mixin class _$SavedLocationCopyWith<$Res> implements $SavedLocationCopyWith<$Res> {
  factory _$SavedLocationCopyWith(_SavedLocation value, $Res Function(_SavedLocation) _then) = __$SavedLocationCopyWithImpl;
@override @useResult
$Res call({
 GeoPoint point, DateTime savedAt, String? landmark
});




}
/// @nodoc
class __$SavedLocationCopyWithImpl<$Res>
    implements _$SavedLocationCopyWith<$Res> {
  __$SavedLocationCopyWithImpl(this._self, this._then);

  final _SavedLocation _self;
  final $Res Function(_SavedLocation) _then;

/// Create a copy of SavedLocation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? point = null,Object? savedAt = null,Object? landmark = freezed,}) {
  return _then(_SavedLocation(
point: null == point ? _self.point : point // ignore: cast_nullable_to_non_nullable
as GeoPoint,savedAt: null == savedAt ? _self.savedAt : savedAt // ignore: cast_nullable_to_non_nullable
as DateTime,landmark: freezed == landmark ? _self.landmark : landmark // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on

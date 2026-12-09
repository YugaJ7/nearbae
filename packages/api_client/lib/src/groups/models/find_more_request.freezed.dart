// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'find_more_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FindMoreRequest {


/// Create a copy of FindMoreRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FindMoreRequestCopyWith<FindMoreRequest> get copyWith => _$FindMoreRequestCopyWithImpl<FindMoreRequest>(this as FindMoreRequest, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FindMoreRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FindMoreRequest&&(identical(other.location, _this.location) || other.location == _this.location)&&(identical(other.radiusM, _this.radiusM) || other.radiusM == _this.radiusM)&&(identical(other.landmark, _this.landmark) || other.landmark == _this.landmark));
}


@override
int get hashCode {
  final _this = this as FindMoreRequest;
  return Object.hash(runtimeType,_this.location,_this.radiusM,_this.landmark);
}

@override
String toString() {
  final _this = this as FindMoreRequest;
  return 'FindMoreRequest(location: ${_this.location}, radiusM: ${_this.radiusM}, landmark: ${_this.landmark})';
}


}

/// @nodoc
abstract mixin class $FindMoreRequestCopyWith<$Res>  {
  factory $FindMoreRequestCopyWith(FindMoreRequest value, $Res Function(FindMoreRequest) _then) = _$FindMoreRequestCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, disallowNullValue: true) GeoPointInput location,@JsonKey(disallowNullValue: true, includeIfNull: false, fromJson: FindMoreRequest._read_radiusM, toJson: FindMoreRequest._write_radiusM) RadiusM? radiusM,@JsonKey(disallowNullValue: true, includeIfNull: false) String? landmark
});


$GeoPointInputCopyWith<$Res> get location;

}
/// @nodoc
class _$FindMoreRequestCopyWithImpl<$Res>
    implements $FindMoreRequestCopyWith<$Res> {
  _$FindMoreRequestCopyWithImpl(this._self, this._then);

  final FindMoreRequest _self;
  final $Res Function(FindMoreRequest) _then;

/// Create a copy of FindMoreRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? location = null,Object? radiusM = freezed,Object? landmark = freezed,}) {
  return _then(FindMoreRequest(
location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as GeoPointInput,radiusM: freezed == radiusM ? _self.radiusM : radiusM // ignore: cast_nullable_to_non_nullable
as RadiusM?,landmark: freezed == landmark ? _self.landmark : landmark // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of FindMoreRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointInputCopyWith<$Res> get location {
  
  return $GeoPointInputCopyWith<$Res>(_self.location, (value) {
    return _then(_self.copyWith(location: value));
  });
}
}


/// Adds pattern-matching-related methods to [FindMoreRequest].
extension FindMoreRequestPatterns on FindMoreRequest {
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

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'circle_create_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CircleCreateRequest {


/// Create a copy of CircleCreateRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CircleCreateRequestCopyWith<CircleCreateRequest> get copyWith => _$CircleCreateRequestCopyWithImpl<CircleCreateRequest>(this as CircleCreateRequest, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CircleCreateRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CircleCreateRequest&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.location, _this.location) || other.location == _this.location)&&(identical(other.landmark, _this.landmark) || other.landmark == _this.landmark)&&(identical(other.womenOnly, _this.womenOnly) || other.womenOnly == _this.womenOnly));
}


@override
int get hashCode {
  final _this = this as CircleCreateRequest;
  return Object.hash(runtimeType,_this.name,_this.type,_this.city,_this.location,_this.landmark,_this.womenOnly);
}

@override
String toString() {
  final _this = this as CircleCreateRequest;
  return 'CircleCreateRequest(name: ${_this.name}, type: ${_this.type}, city: ${_this.city}, location: ${_this.location}, landmark: ${_this.landmark}, womenOnly: ${_this.womenOnly})';
}


}

/// @nodoc
abstract mixin class $CircleCreateRequestCopyWith<$Res>  {
  factory $CircleCreateRequestCopyWith(CircleCreateRequest value, $Res Function(CircleCreateRequest) _then) = _$CircleCreateRequestCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, disallowNullValue: true) String name,@JsonKey(required: true, disallowNullValue: true, fromJson: CircleCreateRequest._read_type, toJson: CircleCreateRequest._write_type) CircleType type,@JsonKey(required: true, disallowNullValue: true) String city,@JsonKey(required: true, disallowNullValue: true) GeoPointInput location,@JsonKey(disallowNullValue: true, includeIfNull: false) String? landmark,@JsonKey(required: true, disallowNullValue: true) bool womenOnly
});


$GeoPointInputCopyWith<$Res> get location;

}
/// @nodoc
class _$CircleCreateRequestCopyWithImpl<$Res>
    implements $CircleCreateRequestCopyWith<$Res> {
  _$CircleCreateRequestCopyWithImpl(this._self, this._then);

  final CircleCreateRequest _self;
  final $Res Function(CircleCreateRequest) _then;

/// Create a copy of CircleCreateRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? type = null,Object? city = null,Object? location = null,Object? landmark = freezed,Object? womenOnly = null,}) {
  return _then(CircleCreateRequest(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as CircleType,city: null == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as GeoPointInput,landmark: freezed == landmark ? _self.landmark : landmark // ignore: cast_nullable_to_non_nullable
as String?,womenOnly: null == womenOnly ? _self.womenOnly : womenOnly // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of CircleCreateRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointInputCopyWith<$Res> get location {
  
  return $GeoPointInputCopyWith<$Res>(_self.location, (value) {
    return _then(_self.copyWith(location: value));
  });
}
}


/// Adds pattern-matching-related methods to [CircleCreateRequest].
extension CircleCreateRequestPatterns on CircleCreateRequest {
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

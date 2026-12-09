// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'request_create_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RequestCreateRequest {


/// Create a copy of RequestCreateRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestCreateRequestCopyWith<RequestCreateRequest> get copyWith => _$RequestCreateRequestCopyWithImpl<RequestCreateRequest>(this as RequestCreateRequest, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RequestCreateRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestCreateRequest&&(identical(other.toIntentId, _this.toIntentId) || other.toIntentId == _this.toIntentId));
}


@override
int get hashCode {
  final _this = this as RequestCreateRequest;
  return Object.hash(runtimeType,_this.toIntentId);
}

@override
String toString() {
  final _this = this as RequestCreateRequest;
  return 'RequestCreateRequest(toIntentId: ${_this.toIntentId})';
}


}

/// @nodoc
abstract mixin class $RequestCreateRequestCopyWith<$Res>  {
  factory $RequestCreateRequestCopyWith(RequestCreateRequest value, $Res Function(RequestCreateRequest) _then) = _$RequestCreateRequestCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, fromJson: RequestCreateRequest._read_toIntentId, toJson: RequestCreateRequest._write_toIntentId) ObjectId toIntentId
});


$ObjectIdCopyWith<$Res> get toIntentId;

}
/// @nodoc
class _$RequestCreateRequestCopyWithImpl<$Res>
    implements $RequestCreateRequestCopyWith<$Res> {
  _$RequestCreateRequestCopyWithImpl(this._self, this._then);

  final RequestCreateRequest _self;
  final $Res Function(RequestCreateRequest) _then;

/// Create a copy of RequestCreateRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? toIntentId = null,}) {
  return _then(RequestCreateRequest(
toIntentId: null == toIntentId ? _self.toIntentId : toIntentId // ignore: cast_nullable_to_non_nullable
as ObjectId,
  ));
}
/// Create a copy of RequestCreateRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res> get toIntentId {
  
  return $ObjectIdCopyWith<$Res>(_self.toIntentId, (value) {
    return _then(_self.copyWith(toIntentId: value));
  });
}
}


/// Adds pattern-matching-related methods to [RequestCreateRequest].
extension RequestCreateRequestPatterns on RequestCreateRequest {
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

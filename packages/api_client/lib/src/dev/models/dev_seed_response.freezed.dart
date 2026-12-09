// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'dev_seed_response.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DevSeedResponse {


/// Create a copy of DevSeedResponse
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DevSeedResponseCopyWith<DevSeedResponse> get copyWith => _$DevSeedResponseCopyWithImpl<DevSeedResponse>(this as DevSeedResponse, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DevSeedResponse;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DevSeedResponse&&(identical(other.circleId, _this.circleId) || other.circleId == _this.circleId)&&const DeepCollectionEquality().equals(other.userIds, _this.userIds)&&const DeepCollectionEquality().equals(other.intentIds, _this.intentIds)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as DevSeedResponse;
  return Object.hash(runtimeType,_this.circleId,const DeepCollectionEquality().hash(_this.userIds),const DeepCollectionEquality().hash(_this.intentIds),const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as DevSeedResponse;
  return 'DevSeedResponse(circleId: ${_this.circleId}, userIds: ${_this.userIds}, intentIds: ${_this.intentIds}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $DevSeedResponseCopyWith<$Res>  {
  factory $DevSeedResponseCopyWith(DevSeedResponse value, $Res Function(DevSeedResponse) _then) = _$DevSeedResponseCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, fromJson: DevSeedResponse._read_circleId, toJson: DevSeedResponse._write_circleId) ObjectId circleId,@JsonKey(required: true, disallowNullValue: true, fromJson: DevSeedResponse._read_userIds, toJson: DevSeedResponse._write_userIds) List<ObjectId> userIds,@JsonKey(required: true, disallowNullValue: true, fromJson: DevSeedResponse._read_intentIds, toJson: DevSeedResponse._write_intentIds) List<ObjectId> intentIds,@JsonKey(readValue: DevSeedResponse._extras, fromJson: DevSeedResponse._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$ObjectIdCopyWith<$Res> get circleId;

}
/// @nodoc
class _$DevSeedResponseCopyWithImpl<$Res>
    implements $DevSeedResponseCopyWith<$Res> {
  _$DevSeedResponseCopyWithImpl(this._self, this._then);

  final DevSeedResponse _self;
  final $Res Function(DevSeedResponse) _then;

/// Create a copy of DevSeedResponse
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? circleId = null,Object? userIds = null,Object? intentIds = null,Object? additionalProperties = null,}) {
  return _then(DevSeedResponse(
circleId: null == circleId ? _self.circleId : circleId // ignore: cast_nullable_to_non_nullable
as ObjectId,userIds: null == userIds ? _self.userIds : userIds // ignore: cast_nullable_to_non_nullable
as List<ObjectId>,intentIds: null == intentIds ? _self.intentIds : intentIds // ignore: cast_nullable_to_non_nullable
as List<ObjectId>,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of DevSeedResponse
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res> get circleId {
  
  return $ObjectIdCopyWith<$Res>(_self.circleId, (value) {
    return _then(_self.copyWith(circleId: value));
  });
}
}


/// Adds pattern-matching-related methods to [DevSeedResponse].
extension DevSeedResponsePatterns on DevSeedResponse {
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

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rating_prompt.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RatingPrompt {


/// Create a copy of RatingPrompt
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RatingPromptCopyWith<RatingPrompt> get copyWith => _$RatingPromptCopyWithImpl<RatingPrompt>(this as RatingPrompt, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RatingPrompt;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RatingPrompt&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.orderRef, _this.orderRef) || other.orderRef == _this.orderRef)&&(identical(other.platform, _this.platform) || other.platform == _this.platform)&&(identical(other.closedAt, _this.closedAt) || other.closedAt == _this.closedAt)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&const DeepCollectionEquality().equals(other.targets, _this.targets)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as RatingPrompt;
  return Object.hash(runtimeType,_this.id,_this.orderRef,_this.platform,_this.closedAt,_this.expiresAt,const DeepCollectionEquality().hash(_this.targets),const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as RatingPrompt;
  return 'RatingPrompt(id: ${_this.id}, orderRef: ${_this.orderRef}, platform: ${_this.platform}, closedAt: ${_this.closedAt}, expiresAt: ${_this.expiresAt}, targets: ${_this.targets}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $RatingPromptCopyWith<$Res>  {
  factory $RatingPromptCopyWith(RatingPrompt value, $Res Function(RatingPrompt) _then) = _$RatingPromptCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, fromJson: RatingPrompt._read_id, toJson: RatingPrompt._write_id) ObjectId id,@JsonKey(required: true, disallowNullValue: true) String orderRef,@JsonKey(required: true, disallowNullValue: true, fromJson: RatingPrompt._read_platform, toJson: RatingPrompt._write_platform) Platform platform,@JsonKey(required: true, disallowNullValue: true, fromJson: RatingPrompt._read_closedAt, toJson: RatingPrompt._write_closedAt) DateTime closedAt,@JsonKey(required: true, disallowNullValue: true, fromJson: RatingPrompt._read_expiresAt, toJson: RatingPrompt._write_expiresAt) DateTime expiresAt,@JsonKey(required: true, disallowNullValue: true) List<RatingPromptTarget> targets,@JsonKey(readValue: RatingPrompt._extras, fromJson: RatingPrompt._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$ObjectIdCopyWith<$Res> get id;

}
/// @nodoc
class _$RatingPromptCopyWithImpl<$Res>
    implements $RatingPromptCopyWith<$Res> {
  _$RatingPromptCopyWithImpl(this._self, this._then);

  final RatingPrompt _self;
  final $Res Function(RatingPrompt) _then;

/// Create a copy of RatingPrompt
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? orderRef = null,Object? platform = null,Object? closedAt = null,Object? expiresAt = null,Object? targets = null,Object? additionalProperties = null,}) {
  return _then(RatingPrompt(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as ObjectId,orderRef: null == orderRef ? _self.orderRef : orderRef // ignore: cast_nullable_to_non_nullable
as String,platform: null == platform ? _self.platform : platform // ignore: cast_nullable_to_non_nullable
as Platform,closedAt: null == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,targets: null == targets ? _self.targets : targets // ignore: cast_nullable_to_non_nullable
as List<RatingPromptTarget>,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of RatingPrompt
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res> get id {
  
  return $ObjectIdCopyWith<$Res>(_self.id, (value) {
    return _then(_self.copyWith(id: value));
  });
}
}


/// Adds pattern-matching-related methods to [RatingPrompt].
extension RatingPromptPatterns on RatingPrompt {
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

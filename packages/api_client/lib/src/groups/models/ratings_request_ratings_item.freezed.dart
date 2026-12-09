// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ratings_request_ratings_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RatingsRequestRatingsItem {


/// Create a copy of RatingsRequestRatingsItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RatingsRequestRatingsItemCopyWith<RatingsRequestRatingsItem> get copyWith => _$RatingsRequestRatingsItemCopyWithImpl<RatingsRequestRatingsItem>(this as RatingsRequestRatingsItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RatingsRequestRatingsItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RatingsRequestRatingsItem&&(identical(other.toUserId, _this.toUserId) || other.toUserId == _this.toUserId)&&(identical(other.positive, _this.positive) || other.positive == _this.positive)&&const DeepCollectionEquality().equals(other.tags, _this.tags));
}


@override
int get hashCode {
  final _this = this as RatingsRequestRatingsItem;
  return Object.hash(runtimeType,_this.toUserId,_this.positive,const DeepCollectionEquality().hash(_this.tags));
}

@override
String toString() {
  final _this = this as RatingsRequestRatingsItem;
  return 'RatingsRequestRatingsItem(toUserId: ${_this.toUserId}, positive: ${_this.positive}, tags: ${_this.tags})';
}


}

/// @nodoc
abstract mixin class $RatingsRequestRatingsItemCopyWith<$Res>  {
  factory $RatingsRequestRatingsItemCopyWith(RatingsRequestRatingsItem value, $Res Function(RatingsRequestRatingsItem) _then) = _$RatingsRequestRatingsItemCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, fromJson: RatingsRequestRatingsItem._read_toUserId, toJson: RatingsRequestRatingsItem._write_toUserId) ObjectId toUserId,@JsonKey(required: true, disallowNullValue: true) bool positive,@JsonKey(disallowNullValue: true, includeIfNull: false, fromJson: RatingsRequestRatingsItem._read_tags, toJson: RatingsRequestRatingsItem._write_tags) List<RatingTag>? tags
});


$ObjectIdCopyWith<$Res> get toUserId;

}
/// @nodoc
class _$RatingsRequestRatingsItemCopyWithImpl<$Res>
    implements $RatingsRequestRatingsItemCopyWith<$Res> {
  _$RatingsRequestRatingsItemCopyWithImpl(this._self, this._then);

  final RatingsRequestRatingsItem _self;
  final $Res Function(RatingsRequestRatingsItem) _then;

/// Create a copy of RatingsRequestRatingsItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? toUserId = null,Object? positive = null,Object? tags = freezed,}) {
  return _then(RatingsRequestRatingsItem(
toUserId: null == toUserId ? _self.toUserId : toUserId // ignore: cast_nullable_to_non_nullable
as ObjectId,positive: null == positive ? _self.positive : positive // ignore: cast_nullable_to_non_nullable
as bool,tags: freezed == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<RatingTag>?,
  ));
}
/// Create a copy of RatingsRequestRatingsItem
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ObjectIdCopyWith<$Res> get toUserId {
  
  return $ObjectIdCopyWith<$Res>(_self.toUserId, (value) {
    return _then(_self.copyWith(toUserId: value));
  });
}
}


/// Adds pattern-matching-related methods to [RatingsRequestRatingsItem].
extension RatingsRequestRatingsItemPatterns on RatingsRequestRatingsItem {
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

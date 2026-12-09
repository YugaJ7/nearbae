// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_stats.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UserStats {


/// Create a copy of UserStats
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserStatsCopyWith<UserStats> get copyWith => _$UserStatsCopyWithImpl<UserStats>(this as UserStats, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as UserStats;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserStats&&(identical(other.ratingUp, _this.ratingUp) || other.ratingUp == _this.ratingUp)&&(identical(other.ratingDown, _this.ratingDown) || other.ratingDown == _this.ratingDown)&&(identical(other.ordersPooled, _this.ordersPooled) || other.ordersPooled == _this.ordersPooled)&&(identical(other.feesSavedInr, _this.feesSavedInr) || other.feesSavedInr == _this.feesSavedInr)&&const DeepCollectionEquality().equals(other.additionalProperties, _this.additionalProperties));
}


@override
int get hashCode {
  final _this = this as UserStats;
  return Object.hash(runtimeType,_this.ratingUp,_this.ratingDown,_this.ordersPooled,_this.feesSavedInr,const DeepCollectionEquality().hash(_this.additionalProperties));
}

@override
String toString() {
  final _this = this as UserStats;
  return 'UserStats(ratingUp: ${_this.ratingUp}, ratingDown: ${_this.ratingDown}, ordersPooled: ${_this.ordersPooled}, feesSavedInr: ${_this.feesSavedInr}, additionalProperties: ${_this.additionalProperties})';
}


}

/// @nodoc
abstract mixin class $UserStatsCopyWith<$Res>  {
  factory $UserStatsCopyWith(UserStats value, $Res Function(UserStats) _then) = _$UserStatsCopyWithImpl;
@useResult
$Res call({
@JsonKey(required: true, disallowNullValue: true, fromJson: UserStats._read_ratingUp, toJson: UserStats._write_ratingUp) int ratingUp,@JsonKey(required: true, disallowNullValue: true, fromJson: UserStats._read_ratingDown, toJson: UserStats._write_ratingDown) int ratingDown,@JsonKey(required: true, disallowNullValue: true, fromJson: UserStats._read_ordersPooled, toJson: UserStats._write_ordersPooled) int ordersPooled,@JsonKey(required: true, fromJson: UserStats._read_feesSavedInr, toJson: UserStats._write_feesSavedInr) Inr feesSavedInr,@JsonKey(readValue: UserStats._extras, fromJson: UserStats._readExtras, includeToJson: false) Map<String, Object?> additionalProperties
});


$InrCopyWith<$Res> get feesSavedInr;

}
/// @nodoc
class _$UserStatsCopyWithImpl<$Res>
    implements $UserStatsCopyWith<$Res> {
  _$UserStatsCopyWithImpl(this._self, this._then);

  final UserStats _self;
  final $Res Function(UserStats) _then;

/// Create a copy of UserStats
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ratingUp = null,Object? ratingDown = null,Object? ordersPooled = null,Object? feesSavedInr = null,Object? additionalProperties = null,}) {
  return _then(UserStats(
ratingUp: null == ratingUp ? _self.ratingUp : ratingUp // ignore: cast_nullable_to_non_nullable
as int,ratingDown: null == ratingDown ? _self.ratingDown : ratingDown // ignore: cast_nullable_to_non_nullable
as int,ordersPooled: null == ordersPooled ? _self.ordersPooled : ordersPooled // ignore: cast_nullable_to_non_nullable
as int,feesSavedInr: null == feesSavedInr ? _self.feesSavedInr : feesSavedInr // ignore: cast_nullable_to_non_nullable
as Inr,additionalProperties: null == additionalProperties ? _self.additionalProperties : additionalProperties // ignore: cast_nullable_to_non_nullable
as Map<String, Object?>,
  ));
}
/// Create a copy of UserStats
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InrCopyWith<$Res> get feesSavedInr {
  
  return $InrCopyWith<$Res>(_self.feesSavedInr, (value) {
    return _then(_self.copyWith(feesSavedInr: value));
  });
}
}


/// Adds pattern-matching-related methods to [UserStats].
extension UserStatsPatterns on UserStats {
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

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'circle_onboarding_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CircleOnboardingState {

 bool get skipped;
/// Create a copy of CircleOnboardingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CircleOnboardingStateCopyWith<CircleOnboardingState> get copyWith => _$CircleOnboardingStateCopyWithImpl<CircleOnboardingState>(this as CircleOnboardingState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CircleOnboardingState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CircleOnboardingState&&(identical(other.skipped, _this.skipped) || other.skipped == _this.skipped));
}


@override
int get hashCode {
  final _this = this as CircleOnboardingState;
  return Object.hash(runtimeType,_this.skipped);
}

@override
String toString() {
  final _this = this as CircleOnboardingState;
  return 'CircleOnboardingState(skipped: ${_this.skipped})';
}


}

/// @nodoc
abstract mixin class $CircleOnboardingStateCopyWith<$Res>  {
  factory $CircleOnboardingStateCopyWith(CircleOnboardingState value, $Res Function(CircleOnboardingState) _then) = _$CircleOnboardingStateCopyWithImpl;
@useResult
$Res call({
 bool skipped
});




}
/// @nodoc
class _$CircleOnboardingStateCopyWithImpl<$Res>
    implements $CircleOnboardingStateCopyWith<$Res> {
  _$CircleOnboardingStateCopyWithImpl(this._self, this._then);

  final CircleOnboardingState _self;
  final $Res Function(CircleOnboardingState) _then;

/// Create a copy of CircleOnboardingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? skipped = null,}) {
  return _then(CircleOnboardingState(
skipped: null == skipped ? _self.skipped : skipped // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CircleOnboardingState].
extension CircleOnboardingStatePatterns on CircleOnboardingState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CircleOnboardingState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CircleOnboardingState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CircleOnboardingState value)  $default,){
final _that = this;
switch (_that) {
case _CircleOnboardingState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CircleOnboardingState value)?  $default,){
final _that = this;
switch (_that) {
case _CircleOnboardingState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool skipped)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CircleOnboardingState() when $default != null:
return $default(_that.skipped);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool skipped)  $default,) {final _that = this;
switch (_that) {
case _CircleOnboardingState():
return $default(_that.skipped);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool skipped)?  $default,) {final _that = this;
switch (_that) {
case _CircleOnboardingState() when $default != null:
return $default(_that.skipped);case _:
  return null;

}
}

}

/// @nodoc


class _CircleOnboardingState implements CircleOnboardingState {
  const _CircleOnboardingState({this.skipped = false});
  

@override@JsonKey() final  bool skipped;

/// Create a copy of CircleOnboardingState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CircleOnboardingStateCopyWith<_CircleOnboardingState> get copyWith => __$CircleOnboardingStateCopyWithImpl<_CircleOnboardingState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CircleOnboardingState&&(identical(other.skipped, skipped) || other.skipped == skipped));
}


@override
int get hashCode {
    return Object.hash(runtimeType,skipped);
}

@override
String toString() {
    return 'CircleOnboardingState(skipped: $skipped)';
}


}

/// @nodoc
abstract mixin class _$CircleOnboardingStateCopyWith<$Res> implements $CircleOnboardingStateCopyWith<$Res> {
  factory _$CircleOnboardingStateCopyWith(_CircleOnboardingState value, $Res Function(_CircleOnboardingState) _then) = __$CircleOnboardingStateCopyWithImpl;
@override @useResult
$Res call({
 bool skipped
});




}
/// @nodoc
class __$CircleOnboardingStateCopyWithImpl<$Res>
    implements _$CircleOnboardingStateCopyWith<$Res> {
  __$CircleOnboardingStateCopyWithImpl(this._self, this._then);

  final _CircleOnboardingState _self;
  final $Res Function(_CircleOnboardingState) _then;

/// Create a copy of CircleOnboardingState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? skipped = null,}) {
  return _then(_CircleOnboardingState(
skipped: null == skipped ? _self.skipped : skipped // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on

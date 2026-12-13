// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'women_only_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WomenOnlyState {

 bool get radarEnabled; bool get canToggleRadar; bool get isToggling; AppFailure? get radarFailure; JoinCircleState get joinState;
/// Create a copy of WomenOnlyState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WomenOnlyStateCopyWith<WomenOnlyState> get copyWith => _$WomenOnlyStateCopyWithImpl<WomenOnlyState>(this as WomenOnlyState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WomenOnlyState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WomenOnlyState&&(identical(other.radarEnabled, _this.radarEnabled) || other.radarEnabled == _this.radarEnabled)&&(identical(other.canToggleRadar, _this.canToggleRadar) || other.canToggleRadar == _this.canToggleRadar)&&(identical(other.isToggling, _this.isToggling) || other.isToggling == _this.isToggling)&&(identical(other.radarFailure, _this.radarFailure) || other.radarFailure == _this.radarFailure)&&(identical(other.joinState, _this.joinState) || other.joinState == _this.joinState));
}


@override
int get hashCode {
  final _this = this as WomenOnlyState;
  return Object.hash(runtimeType,_this.radarEnabled,_this.canToggleRadar,_this.isToggling,_this.radarFailure,_this.joinState);
}

@override
String toString() {
  final _this = this as WomenOnlyState;
  return 'WomenOnlyState(radarEnabled: ${_this.radarEnabled}, canToggleRadar: ${_this.canToggleRadar}, isToggling: ${_this.isToggling}, radarFailure: ${_this.radarFailure}, joinState: ${_this.joinState})';
}


}

/// @nodoc
abstract mixin class $WomenOnlyStateCopyWith<$Res>  {
  factory $WomenOnlyStateCopyWith(WomenOnlyState value, $Res Function(WomenOnlyState) _then) = _$WomenOnlyStateCopyWithImpl;
@useResult
$Res call({
 bool radarEnabled, bool canToggleRadar, bool isToggling, AppFailure? radarFailure, JoinCircleState joinState
});


$JoinCircleStateCopyWith<$Res> get joinState;

}
/// @nodoc
class _$WomenOnlyStateCopyWithImpl<$Res>
    implements $WomenOnlyStateCopyWith<$Res> {
  _$WomenOnlyStateCopyWithImpl(this._self, this._then);

  final WomenOnlyState _self;
  final $Res Function(WomenOnlyState) _then;

/// Create a copy of WomenOnlyState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? radarEnabled = null,Object? canToggleRadar = null,Object? isToggling = null,Object? radarFailure = freezed,Object? joinState = null,}) {
  return _then(WomenOnlyState(
radarEnabled: null == radarEnabled ? _self.radarEnabled : radarEnabled // ignore: cast_nullable_to_non_nullable
as bool,canToggleRadar: null == canToggleRadar ? _self.canToggleRadar : canToggleRadar // ignore: cast_nullable_to_non_nullable
as bool,isToggling: null == isToggling ? _self.isToggling : isToggling // ignore: cast_nullable_to_non_nullable
as bool,radarFailure: freezed == radarFailure ? _self.radarFailure : radarFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,joinState: null == joinState ? _self.joinState : joinState // ignore: cast_nullable_to_non_nullable
as JoinCircleState,
  ));
}
/// Create a copy of WomenOnlyState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$JoinCircleStateCopyWith<$Res> get joinState {
  
  return $JoinCircleStateCopyWith<$Res>(_self.joinState, (value) {
    return _then(_self.copyWith(joinState: value));
  });
}
}


/// Adds pattern-matching-related methods to [WomenOnlyState].
extension WomenOnlyStatePatterns on WomenOnlyState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WomenOnlyState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WomenOnlyState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WomenOnlyState value)  $default,){
final _that = this;
switch (_that) {
case _WomenOnlyState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WomenOnlyState value)?  $default,){
final _that = this;
switch (_that) {
case _WomenOnlyState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool radarEnabled,  bool canToggleRadar,  bool isToggling,  AppFailure? radarFailure,  JoinCircleState joinState)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WomenOnlyState() when $default != null:
return $default(_that.radarEnabled,_that.canToggleRadar,_that.isToggling,_that.radarFailure,_that.joinState);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool radarEnabled,  bool canToggleRadar,  bool isToggling,  AppFailure? radarFailure,  JoinCircleState joinState)  $default,) {final _that = this;
switch (_that) {
case _WomenOnlyState():
return $default(_that.radarEnabled,_that.canToggleRadar,_that.isToggling,_that.radarFailure,_that.joinState);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool radarEnabled,  bool canToggleRadar,  bool isToggling,  AppFailure? radarFailure,  JoinCircleState joinState)?  $default,) {final _that = this;
switch (_that) {
case _WomenOnlyState() when $default != null:
return $default(_that.radarEnabled,_that.canToggleRadar,_that.isToggling,_that.radarFailure,_that.joinState);case _:
  return null;

}
}

}

/// @nodoc


class _WomenOnlyState implements WomenOnlyState {
  const _WomenOnlyState({this.radarEnabled = false, this.canToggleRadar = false, this.isToggling = false, this.radarFailure, this.joinState = const JoinCircleState.idle()});
  

@override@JsonKey() final  bool radarEnabled;
@override@JsonKey() final  bool canToggleRadar;
@override@JsonKey() final  bool isToggling;
@override final  AppFailure? radarFailure;
@override@JsonKey() final  JoinCircleState joinState;

/// Create a copy of WomenOnlyState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WomenOnlyStateCopyWith<_WomenOnlyState> get copyWith => __$WomenOnlyStateCopyWithImpl<_WomenOnlyState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WomenOnlyState&&(identical(other.radarEnabled, radarEnabled) || other.radarEnabled == radarEnabled)&&(identical(other.canToggleRadar, canToggleRadar) || other.canToggleRadar == canToggleRadar)&&(identical(other.isToggling, isToggling) || other.isToggling == isToggling)&&(identical(other.radarFailure, radarFailure) || other.radarFailure == radarFailure)&&(identical(other.joinState, joinState) || other.joinState == joinState));
}


@override
int get hashCode {
    return Object.hash(runtimeType,radarEnabled,canToggleRadar,isToggling,radarFailure,joinState);
}

@override
String toString() {
    return 'WomenOnlyState(radarEnabled: $radarEnabled, canToggleRadar: $canToggleRadar, isToggling: $isToggling, radarFailure: $radarFailure, joinState: $joinState)';
}


}

/// @nodoc
abstract mixin class _$WomenOnlyStateCopyWith<$Res> implements $WomenOnlyStateCopyWith<$Res> {
  factory _$WomenOnlyStateCopyWith(_WomenOnlyState value, $Res Function(_WomenOnlyState) _then) = __$WomenOnlyStateCopyWithImpl;
@override @useResult
$Res call({
 bool radarEnabled, bool canToggleRadar, bool isToggling, AppFailure? radarFailure, JoinCircleState joinState
});


@override $JoinCircleStateCopyWith<$Res> get joinState;

}
/// @nodoc
class __$WomenOnlyStateCopyWithImpl<$Res>
    implements _$WomenOnlyStateCopyWith<$Res> {
  __$WomenOnlyStateCopyWithImpl(this._self, this._then);

  final _WomenOnlyState _self;
  final $Res Function(_WomenOnlyState) _then;

/// Create a copy of WomenOnlyState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? radarEnabled = null,Object? canToggleRadar = null,Object? isToggling = null,Object? radarFailure = freezed,Object? joinState = null,}) {
  return _then(_WomenOnlyState(
radarEnabled: null == radarEnabled ? _self.radarEnabled : radarEnabled // ignore: cast_nullable_to_non_nullable
as bool,canToggleRadar: null == canToggleRadar ? _self.canToggleRadar : canToggleRadar // ignore: cast_nullable_to_non_nullable
as bool,isToggling: null == isToggling ? _self.isToggling : isToggling // ignore: cast_nullable_to_non_nullable
as bool,radarFailure: freezed == radarFailure ? _self.radarFailure : radarFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,joinState: null == joinState ? _self.joinState : joinState // ignore: cast_nullable_to_non_nullable
as JoinCircleState,
  ));
}

/// Create a copy of WomenOnlyState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$JoinCircleStateCopyWith<$Res> get joinState {
  
  return $JoinCircleStateCopyWith<$Res>(_self.joinState, (value) {
    return _then(_self.copyWith(joinState: value));
  });
}
}

// dart format on

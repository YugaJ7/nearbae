// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'join_circle_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$JoinCircleState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is JoinCircleState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'JoinCircleState()';
}


}

/// @nodoc
class $JoinCircleStateCopyWith<$Res>  {
$JoinCircleStateCopyWith(JoinCircleState _, $Res Function(JoinCircleState) __);
}


/// Adds pattern-matching-related methods to [JoinCircleState].
extension JoinCircleStatePatterns on JoinCircleState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( JoinCircleIdle value)?  idle,TResult Function( JoinCircleInvalidCode value)?  invalidCode,TResult Function( JoinCircleLoading value)?  loading,TResult Function( JoinCirclePreviewed value)?  previewed,TResult Function( JoinCircleJoined value)?  joined,TResult Function( JoinCircleLocked value)?  locked,TResult Function( JoinCircleFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case JoinCircleIdle() when idle != null:
return idle(_that);case JoinCircleInvalidCode() when invalidCode != null:
return invalidCode(_that);case JoinCircleLoading() when loading != null:
return loading(_that);case JoinCirclePreviewed() when previewed != null:
return previewed(_that);case JoinCircleJoined() when joined != null:
return joined(_that);case JoinCircleLocked() when locked != null:
return locked(_that);case JoinCircleFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( JoinCircleIdle value)  idle,required TResult Function( JoinCircleInvalidCode value)  invalidCode,required TResult Function( JoinCircleLoading value)  loading,required TResult Function( JoinCirclePreviewed value)  previewed,required TResult Function( JoinCircleJoined value)  joined,required TResult Function( JoinCircleLocked value)  locked,required TResult Function( JoinCircleFailure value)  failure,}){
final _that = this;
switch (_that) {
case JoinCircleIdle():
return idle(_that);case JoinCircleInvalidCode():
return invalidCode(_that);case JoinCircleLoading():
return loading(_that);case JoinCirclePreviewed():
return previewed(_that);case JoinCircleJoined():
return joined(_that);case JoinCircleLocked():
return locked(_that);case JoinCircleFailure():
return failure(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( JoinCircleIdle value)?  idle,TResult? Function( JoinCircleInvalidCode value)?  invalidCode,TResult? Function( JoinCircleLoading value)?  loading,TResult? Function( JoinCirclePreviewed value)?  previewed,TResult? Function( JoinCircleJoined value)?  joined,TResult? Function( JoinCircleLocked value)?  locked,TResult? Function( JoinCircleFailure value)?  failure,}){
final _that = this;
switch (_that) {
case JoinCircleIdle() when idle != null:
return idle(_that);case JoinCircleInvalidCode() when invalidCode != null:
return invalidCode(_that);case JoinCircleLoading() when loading != null:
return loading(_that);case JoinCirclePreviewed() when previewed != null:
return previewed(_that);case JoinCircleJoined() when joined != null:
return joined(_that);case JoinCircleLocked() when locked != null:
return locked(_that);case JoinCircleFailure() when failure != null:
return failure(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function()?  invalidCode,TResult Function()?  loading,TResult Function( Circle circle,  String code)?  previewed,TResult Function( MyCircle circle)?  joined,TResult Function( AppFailure failure)?  locked,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case JoinCircleIdle() when idle != null:
return idle();case JoinCircleInvalidCode() when invalidCode != null:
return invalidCode();case JoinCircleLoading() when loading != null:
return loading();case JoinCirclePreviewed() when previewed != null:
return previewed(_that.circle,_that.code);case JoinCircleJoined() when joined != null:
return joined(_that.circle);case JoinCircleLocked() when locked != null:
return locked(_that.failure);case JoinCircleFailure() when failure != null:
return failure(_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function()  invalidCode,required TResult Function()  loading,required TResult Function( Circle circle,  String code)  previewed,required TResult Function( MyCircle circle)  joined,required TResult Function( AppFailure failure)  locked,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case JoinCircleIdle():
return idle();case JoinCircleInvalidCode():
return invalidCode();case JoinCircleLoading():
return loading();case JoinCirclePreviewed():
return previewed(_that.circle,_that.code);case JoinCircleJoined():
return joined(_that.circle);case JoinCircleLocked():
return locked(_that.failure);case JoinCircleFailure():
return failure(_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function()?  invalidCode,TResult? Function()?  loading,TResult? Function( Circle circle,  String code)?  previewed,TResult? Function( MyCircle circle)?  joined,TResult? Function( AppFailure failure)?  locked,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case JoinCircleIdle() when idle != null:
return idle();case JoinCircleInvalidCode() when invalidCode != null:
return invalidCode();case JoinCircleLoading() when loading != null:
return loading();case JoinCirclePreviewed() when previewed != null:
return previewed(_that.circle,_that.code);case JoinCircleJoined() when joined != null:
return joined(_that.circle);case JoinCircleLocked() when locked != null:
return locked(_that.failure);case JoinCircleFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class JoinCircleIdle implements JoinCircleState {
  const JoinCircleIdle();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is JoinCircleIdle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'JoinCircleState.idle()';
}


}




/// @nodoc


class JoinCircleInvalidCode implements JoinCircleState {
  const JoinCircleInvalidCode();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is JoinCircleInvalidCode);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'JoinCircleState.invalidCode()';
}


}




/// @nodoc


class JoinCircleLoading implements JoinCircleState {
  const JoinCircleLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is JoinCircleLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'JoinCircleState.loading()';
}


}




/// @nodoc


class JoinCirclePreviewed implements JoinCircleState {
  const JoinCirclePreviewed({required this.circle, required this.code});
  

 final  Circle circle;
 final  String code;

/// Create a copy of JoinCircleState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JoinCirclePreviewedCopyWith<JoinCirclePreviewed> get copyWith => _$JoinCirclePreviewedCopyWithImpl<JoinCirclePreviewed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is JoinCirclePreviewed&&(identical(other.circle, circle) || other.circle == circle)&&(identical(other.code, code) || other.code == code));
}


@override
int get hashCode {
    return Object.hash(runtimeType,circle,code);
}

@override
String toString() {
    return 'JoinCircleState.previewed(circle: $circle, code: $code)';
}


}

/// @nodoc
abstract mixin class $JoinCirclePreviewedCopyWith<$Res> implements $JoinCircleStateCopyWith<$Res> {
  factory $JoinCirclePreviewedCopyWith(JoinCirclePreviewed value, $Res Function(JoinCirclePreviewed) _then) = _$JoinCirclePreviewedCopyWithImpl;
@useResult
$Res call({
 Circle circle, String code
});


$CircleCopyWith<$Res> get circle;

}
/// @nodoc
class _$JoinCirclePreviewedCopyWithImpl<$Res>
    implements $JoinCirclePreviewedCopyWith<$Res> {
  _$JoinCirclePreviewedCopyWithImpl(this._self, this._then);

  final JoinCirclePreviewed _self;
  final $Res Function(JoinCirclePreviewed) _then;

/// Create a copy of JoinCircleState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? circle = null,Object? code = null,}) {
  return _then(JoinCirclePreviewed(
circle: null == circle ? _self.circle : circle // ignore: cast_nullable_to_non_nullable
as Circle,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of JoinCircleState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CircleCopyWith<$Res> get circle {
  
  return $CircleCopyWith<$Res>(_self.circle, (value) {
    return _then(_self.copyWith(circle: value));
  });
}
}

/// @nodoc


class JoinCircleJoined implements JoinCircleState {
  const JoinCircleJoined(this.circle);
  

 final  MyCircle circle;

/// Create a copy of JoinCircleState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JoinCircleJoinedCopyWith<JoinCircleJoined> get copyWith => _$JoinCircleJoinedCopyWithImpl<JoinCircleJoined>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is JoinCircleJoined&&(identical(other.circle, circle) || other.circle == circle));
}


@override
int get hashCode {
    return Object.hash(runtimeType,circle);
}

@override
String toString() {
    return 'JoinCircleState.joined(circle: $circle)';
}


}

/// @nodoc
abstract mixin class $JoinCircleJoinedCopyWith<$Res> implements $JoinCircleStateCopyWith<$Res> {
  factory $JoinCircleJoinedCopyWith(JoinCircleJoined value, $Res Function(JoinCircleJoined) _then) = _$JoinCircleJoinedCopyWithImpl;
@useResult
$Res call({
 MyCircle circle
});


$MyCircleCopyWith<$Res> get circle;

}
/// @nodoc
class _$JoinCircleJoinedCopyWithImpl<$Res>
    implements $JoinCircleJoinedCopyWith<$Res> {
  _$JoinCircleJoinedCopyWithImpl(this._self, this._then);

  final JoinCircleJoined _self;
  final $Res Function(JoinCircleJoined) _then;

/// Create a copy of JoinCircleState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? circle = null,}) {
  return _then(JoinCircleJoined(
null == circle ? _self.circle : circle // ignore: cast_nullable_to_non_nullable
as MyCircle,
  ));
}

/// Create a copy of JoinCircleState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MyCircleCopyWith<$Res> get circle {
  
  return $MyCircleCopyWith<$Res>(_self.circle, (value) {
    return _then(_self.copyWith(circle: value));
  });
}
}

/// @nodoc


class JoinCircleLocked implements JoinCircleState {
  const JoinCircleLocked(this.failure);
  

 final  AppFailure failure;

/// Create a copy of JoinCircleState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JoinCircleLockedCopyWith<JoinCircleLocked> get copyWith => _$JoinCircleLockedCopyWithImpl<JoinCircleLocked>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is JoinCircleLocked&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'JoinCircleState.locked(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $JoinCircleLockedCopyWith<$Res> implements $JoinCircleStateCopyWith<$Res> {
  factory $JoinCircleLockedCopyWith(JoinCircleLocked value, $Res Function(JoinCircleLocked) _then) = _$JoinCircleLockedCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$JoinCircleLockedCopyWithImpl<$Res>
    implements $JoinCircleLockedCopyWith<$Res> {
  _$JoinCircleLockedCopyWithImpl(this._self, this._then);

  final JoinCircleLocked _self;
  final $Res Function(JoinCircleLocked) _then;

/// Create a copy of JoinCircleState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(JoinCircleLocked(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc


class JoinCircleFailure implements JoinCircleState {
  const JoinCircleFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of JoinCircleState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JoinCircleFailureCopyWith<JoinCircleFailure> get copyWith => _$JoinCircleFailureCopyWithImpl<JoinCircleFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is JoinCircleFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'JoinCircleState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $JoinCircleFailureCopyWith<$Res> implements $JoinCircleStateCopyWith<$Res> {
  factory $JoinCircleFailureCopyWith(JoinCircleFailure value, $Res Function(JoinCircleFailure) _then) = _$JoinCircleFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$JoinCircleFailureCopyWithImpl<$Res>
    implements $JoinCircleFailureCopyWith<$Res> {
  _$JoinCircleFailureCopyWithImpl(this._self, this._then);

  final JoinCircleFailure _self;
  final $Res Function(JoinCircleFailure) _then;

/// Create a copy of JoinCircleState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(JoinCircleFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on

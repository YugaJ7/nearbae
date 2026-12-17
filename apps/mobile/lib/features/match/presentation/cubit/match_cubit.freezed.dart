// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'match_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MatchState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MatchState()';
}


}

/// @nodoc
class $MatchStateCopyWith<$Res>  {
$MatchStateCopyWith(MatchState _, $Res Function(MatchState) __);
}


/// Adds pattern-matching-related methods to [MatchState].
extension MatchStatePatterns on MatchState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( MatchInitial value)?  initial,TResult Function( MatchLoading value)?  loading,TResult Function( MatchLoaded value)?  loaded,TResult Function( MatchFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case MatchInitial() when initial != null:
return initial(_that);case MatchLoading() when loading != null:
return loading(_that);case MatchLoaded() when loaded != null:
return loaded(_that);case MatchFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( MatchInitial value)  initial,required TResult Function( MatchLoading value)  loading,required TResult Function( MatchLoaded value)  loaded,required TResult Function( MatchFailure value)  failure,}){
final _that = this;
switch (_that) {
case MatchInitial():
return initial(_that);case MatchLoading():
return loading(_that);case MatchLoaded():
return loaded(_that);case MatchFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( MatchInitial value)?  initial,TResult? Function( MatchLoading value)?  loading,TResult? Function( MatchLoaded value)?  loaded,TResult? Function( MatchFailure value)?  failure,}){
final _that = this;
switch (_that) {
case MatchInitial() when initial != null:
return initial(_that);case MatchLoading() when loading != null:
return loading(_that);case MatchLoaded() when loaded != null:
return loaded(_that);case MatchFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( MatchGroup group)?  loaded,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case MatchInitial() when initial != null:
return initial();case MatchLoading() when loading != null:
return loading();case MatchLoaded() when loaded != null:
return loaded(_that.group);case MatchFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( MatchGroup group)  loaded,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case MatchInitial():
return initial();case MatchLoading():
return loading();case MatchLoaded():
return loaded(_that.group);case MatchFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( MatchGroup group)?  loaded,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case MatchInitial() when initial != null:
return initial();case MatchLoading() when loading != null:
return loading();case MatchLoaded() when loaded != null:
return loaded(_that.group);case MatchFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class MatchInitial implements MatchState {
  const MatchInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MatchState.initial()';
}


}




/// @nodoc


class MatchLoading implements MatchState {
  const MatchLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'MatchState.loading()';
}


}




/// @nodoc


class MatchLoaded implements MatchState {
  const MatchLoaded(this.group);
  

 final  MatchGroup group;

/// Create a copy of MatchState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchLoadedCopyWith<MatchLoaded> get copyWith => _$MatchLoadedCopyWithImpl<MatchLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchLoaded&&(identical(other.group, group) || other.group == group));
}


@override
int get hashCode {
    return Object.hash(runtimeType,group);
}

@override
String toString() {
    return 'MatchState.loaded(group: $group)';
}


}

/// @nodoc
abstract mixin class $MatchLoadedCopyWith<$Res> implements $MatchStateCopyWith<$Res> {
  factory $MatchLoadedCopyWith(MatchLoaded value, $Res Function(MatchLoaded) _then) = _$MatchLoadedCopyWithImpl;
@useResult
$Res call({
 MatchGroup group
});


$MatchGroupCopyWith<$Res> get group;

}
/// @nodoc
class _$MatchLoadedCopyWithImpl<$Res>
    implements $MatchLoadedCopyWith<$Res> {
  _$MatchLoadedCopyWithImpl(this._self, this._then);

  final MatchLoaded _self;
  final $Res Function(MatchLoaded) _then;

/// Create a copy of MatchState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? group = null,}) {
  return _then(MatchLoaded(
null == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as MatchGroup,
  ));
}

/// Create a copy of MatchState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$MatchGroupCopyWith<$Res> get group {
  
  return $MatchGroupCopyWith<$Res>(_self.group, (value) {
    return _then(_self.copyWith(group: value));
  });
}
}

/// @nodoc


class MatchFailure implements MatchState {
  const MatchFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of MatchState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchFailureCopyWith<MatchFailure> get copyWith => _$MatchFailureCopyWithImpl<MatchFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'MatchState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $MatchFailureCopyWith<$Res> implements $MatchStateCopyWith<$Res> {
  factory $MatchFailureCopyWith(MatchFailure value, $Res Function(MatchFailure) _then) = _$MatchFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$MatchFailureCopyWithImpl<$Res>
    implements $MatchFailureCopyWith<$Res> {
  _$MatchFailureCopyWithImpl(this._self, this._then);

  final MatchFailure _self;
  final $Res Function(MatchFailure) _then;

/// Create a copy of MatchState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(MatchFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on

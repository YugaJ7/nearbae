// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rating_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RatingState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RatingState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RatingState()';
}


}

/// @nodoc
class $RatingStateCopyWith<$Res>  {
$RatingStateCopyWith(RatingState _, $Res Function(RatingState) __);
}


/// Adds pattern-matching-related methods to [RatingState].
extension RatingStatePatterns on RatingState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( RatingInitial value)?  initial,TResult Function( RatingLoading value)?  loading,TResult Function( RatingLoaded value)?  loaded,TResult Function( RatingSubmitted value)?  submitted,TResult Function( RatingSkipped value)?  skipped,TResult Function( RatingExpired value)?  expired,TResult Function( RatingFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case RatingInitial() when initial != null:
return initial(_that);case RatingLoading() when loading != null:
return loading(_that);case RatingLoaded() when loaded != null:
return loaded(_that);case RatingSubmitted() when submitted != null:
return submitted(_that);case RatingSkipped() when skipped != null:
return skipped(_that);case RatingExpired() when expired != null:
return expired(_that);case RatingFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( RatingInitial value)  initial,required TResult Function( RatingLoading value)  loading,required TResult Function( RatingLoaded value)  loaded,required TResult Function( RatingSubmitted value)  submitted,required TResult Function( RatingSkipped value)  skipped,required TResult Function( RatingExpired value)  expired,required TResult Function( RatingFailure value)  failure,}){
final _that = this;
switch (_that) {
case RatingInitial():
return initial(_that);case RatingLoading():
return loading(_that);case RatingLoaded():
return loaded(_that);case RatingSubmitted():
return submitted(_that);case RatingSkipped():
return skipped(_that);case RatingExpired():
return expired(_that);case RatingFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( RatingInitial value)?  initial,TResult? Function( RatingLoading value)?  loading,TResult? Function( RatingLoaded value)?  loaded,TResult? Function( RatingSubmitted value)?  submitted,TResult? Function( RatingSkipped value)?  skipped,TResult? Function( RatingExpired value)?  expired,TResult? Function( RatingFailure value)?  failure,}){
final _that = this;
switch (_that) {
case RatingInitial() when initial != null:
return initial(_that);case RatingLoading() when loading != null:
return loading(_that);case RatingLoaded() when loaded != null:
return loaded(_that);case RatingSubmitted() when submitted != null:
return submitted(_that);case RatingSkipped() when skipped != null:
return skipped(_that);case RatingExpired() when expired != null:
return expired(_that);case RatingFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( RatingPrompt prompt,  Map<String, NbRatingVote> votes,  Map<String, Set<RatingTag>> tags,  bool isSubmitting,  AppFailure? actionFailure)?  loaded,TResult Function()?  submitted,TResult Function()?  skipped,TResult Function()?  expired,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case RatingInitial() when initial != null:
return initial();case RatingLoading() when loading != null:
return loading();case RatingLoaded() when loaded != null:
return loaded(_that.prompt,_that.votes,_that.tags,_that.isSubmitting,_that.actionFailure);case RatingSubmitted() when submitted != null:
return submitted();case RatingSkipped() when skipped != null:
return skipped();case RatingExpired() when expired != null:
return expired();case RatingFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( RatingPrompt prompt,  Map<String, NbRatingVote> votes,  Map<String, Set<RatingTag>> tags,  bool isSubmitting,  AppFailure? actionFailure)  loaded,required TResult Function()  submitted,required TResult Function()  skipped,required TResult Function()  expired,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case RatingInitial():
return initial();case RatingLoading():
return loading();case RatingLoaded():
return loaded(_that.prompt,_that.votes,_that.tags,_that.isSubmitting,_that.actionFailure);case RatingSubmitted():
return submitted();case RatingSkipped():
return skipped();case RatingExpired():
return expired();case RatingFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( RatingPrompt prompt,  Map<String, NbRatingVote> votes,  Map<String, Set<RatingTag>> tags,  bool isSubmitting,  AppFailure? actionFailure)?  loaded,TResult? Function()?  submitted,TResult? Function()?  skipped,TResult? Function()?  expired,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case RatingInitial() when initial != null:
return initial();case RatingLoading() when loading != null:
return loading();case RatingLoaded() when loaded != null:
return loaded(_that.prompt,_that.votes,_that.tags,_that.isSubmitting,_that.actionFailure);case RatingSubmitted() when submitted != null:
return submitted();case RatingSkipped() when skipped != null:
return skipped();case RatingExpired() when expired != null:
return expired();case RatingFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class RatingInitial implements RatingState {
  const RatingInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RatingInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RatingState.initial()';
}


}




/// @nodoc


class RatingLoading implements RatingState {
  const RatingLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RatingLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RatingState.loading()';
}


}




/// @nodoc


class RatingLoaded implements RatingState {
  const RatingLoaded({required this.prompt, required  Map<String, NbRatingVote> votes, required  Map<String, Set<RatingTag>> tags, this.isSubmitting = false, this.actionFailure}): _votes = votes,_tags = tags;
  

 final  RatingPrompt prompt;
 final  Map<String, NbRatingVote> _votes;
 Map<String, NbRatingVote> get votes {
  if (_votes is EqualUnmodifiableMapView) return _votes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_votes);
}

 final  Map<String, Set<RatingTag>> _tags;
 Map<String, Set<RatingTag>> get tags {
  if (_tags is EqualUnmodifiableMapView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_tags);
}

@JsonKey() final  bool isSubmitting;
 final  AppFailure? actionFailure;

/// Create a copy of RatingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RatingLoadedCopyWith<RatingLoaded> get copyWith => _$RatingLoadedCopyWithImpl<RatingLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RatingLoaded&&(identical(other.prompt, prompt) || other.prompt == prompt)&&const DeepCollectionEquality().equals(other.votes, _votes)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.isSubmitting, isSubmitting) || other.isSubmitting == isSubmitting)&&(identical(other.actionFailure, actionFailure) || other.actionFailure == actionFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,prompt,const DeepCollectionEquality().hash(_votes),const DeepCollectionEquality().hash(_tags),isSubmitting,actionFailure);
}

@override
String toString() {
    return 'RatingState.loaded(prompt: $prompt, votes: $votes, tags: $tags, isSubmitting: $isSubmitting, actionFailure: $actionFailure)';
}


}

/// @nodoc
abstract mixin class $RatingLoadedCopyWith<$Res> implements $RatingStateCopyWith<$Res> {
  factory $RatingLoadedCopyWith(RatingLoaded value, $Res Function(RatingLoaded) _then) = _$RatingLoadedCopyWithImpl;
@useResult
$Res call({
 RatingPrompt prompt, Map<String, NbRatingVote> votes, Map<String, Set<RatingTag>> tags, bool isSubmitting, AppFailure? actionFailure
});


$RatingPromptCopyWith<$Res> get prompt;

}
/// @nodoc
class _$RatingLoadedCopyWithImpl<$Res>
    implements $RatingLoadedCopyWith<$Res> {
  _$RatingLoadedCopyWithImpl(this._self, this._then);

  final RatingLoaded _self;
  final $Res Function(RatingLoaded) _then;

/// Create a copy of RatingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? prompt = null,Object? votes = null,Object? tags = null,Object? isSubmitting = null,Object? actionFailure = freezed,}) {
  return _then(RatingLoaded(
prompt: null == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as RatingPrompt,votes: null == votes ? _self._votes : votes // ignore: cast_nullable_to_non_nullable
as Map<String, NbRatingVote>,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as Map<String, Set<RatingTag>>,isSubmitting: null == isSubmitting ? _self.isSubmitting : isSubmitting // ignore: cast_nullable_to_non_nullable
as bool,actionFailure: freezed == actionFailure ? _self.actionFailure : actionFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

/// Create a copy of RatingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RatingPromptCopyWith<$Res> get prompt {
  
  return $RatingPromptCopyWith<$Res>(_self.prompt, (value) {
    return _then(_self.copyWith(prompt: value));
  });
}
}

/// @nodoc


class RatingSubmitted implements RatingState {
  const RatingSubmitted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RatingSubmitted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RatingState.submitted()';
}


}




/// @nodoc


class RatingSkipped implements RatingState {
  const RatingSkipped();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RatingSkipped);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RatingState.skipped()';
}


}




/// @nodoc


class RatingExpired implements RatingState {
  const RatingExpired();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RatingExpired);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RatingState.expired()';
}


}




/// @nodoc


class RatingFailure implements RatingState {
  const RatingFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of RatingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RatingFailureCopyWith<RatingFailure> get copyWith => _$RatingFailureCopyWithImpl<RatingFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RatingFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'RatingState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $RatingFailureCopyWith<$Res> implements $RatingStateCopyWith<$Res> {
  factory $RatingFailureCopyWith(RatingFailure value, $Res Function(RatingFailure) _then) = _$RatingFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$RatingFailureCopyWithImpl<$Res>
    implements $RatingFailureCopyWith<$Res> {
  _$RatingFailureCopyWithImpl(this._self, this._then);

  final RatingFailure _self;
  final $Res Function(RatingFailure) _then;

/// Create a copy of RatingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(RatingFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on

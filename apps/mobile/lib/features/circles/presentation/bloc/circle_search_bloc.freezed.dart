// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'circle_search_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CircleSearchEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CircleSearchEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CircleSearchEvent()';
}


}

/// @nodoc
class $CircleSearchEventCopyWith<$Res>  {
$CircleSearchEventCopyWith(CircleSearchEvent _, $Res Function(CircleSearchEvent) __);
}


/// Adds pattern-matching-related methods to [CircleSearchEvent].
extension CircleSearchEventPatterns on CircleSearchEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( CircleSearchStarted value)?  started,TResult Function( CircleSearchQueryChanged value)?  queryChanged,required TResult orElse(),}){
final _that = this;
switch (_that) {
case CircleSearchStarted() when started != null:
return started(_that);case CircleSearchQueryChanged() when queryChanged != null:
return queryChanged(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( CircleSearchStarted value)  started,required TResult Function( CircleSearchQueryChanged value)  queryChanged,}){
final _that = this;
switch (_that) {
case CircleSearchStarted():
return started(_that);case CircleSearchQueryChanged():
return queryChanged(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( CircleSearchStarted value)?  started,TResult? Function( CircleSearchQueryChanged value)?  queryChanged,}){
final _that = this;
switch (_that) {
case CircleSearchStarted() when started != null:
return started(_that);case CircleSearchQueryChanged() when queryChanged != null:
return queryChanged(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( GeoPoint? near)?  started,TResult Function( String query)?  queryChanged,required TResult orElse(),}) {final _that = this;
switch (_that) {
case CircleSearchStarted() when started != null:
return started(_that.near);case CircleSearchQueryChanged() when queryChanged != null:
return queryChanged(_that.query);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( GeoPoint? near)  started,required TResult Function( String query)  queryChanged,}) {final _that = this;
switch (_that) {
case CircleSearchStarted():
return started(_that.near);case CircleSearchQueryChanged():
return queryChanged(_that.query);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( GeoPoint? near)?  started,TResult? Function( String query)?  queryChanged,}) {final _that = this;
switch (_that) {
case CircleSearchStarted() when started != null:
return started(_that.near);case CircleSearchQueryChanged() when queryChanged != null:
return queryChanged(_that.query);case _:
  return null;

}
}

}

/// @nodoc


class CircleSearchStarted implements CircleSearchEvent {
  const CircleSearchStarted({this.near});
  

 final  GeoPoint? near;

/// Create a copy of CircleSearchEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CircleSearchStartedCopyWith<CircleSearchStarted> get copyWith => _$CircleSearchStartedCopyWithImpl<CircleSearchStarted>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CircleSearchStarted&&(identical(other.near, near) || other.near == near));
}


@override
int get hashCode {
    return Object.hash(runtimeType,near);
}

@override
String toString() {
    return 'CircleSearchEvent.started(near: $near)';
}


}

/// @nodoc
abstract mixin class $CircleSearchStartedCopyWith<$Res> implements $CircleSearchEventCopyWith<$Res> {
  factory $CircleSearchStartedCopyWith(CircleSearchStarted value, $Res Function(CircleSearchStarted) _then) = _$CircleSearchStartedCopyWithImpl;
@useResult
$Res call({
 GeoPoint? near
});




}
/// @nodoc
class _$CircleSearchStartedCopyWithImpl<$Res>
    implements $CircleSearchStartedCopyWith<$Res> {
  _$CircleSearchStartedCopyWithImpl(this._self, this._then);

  final CircleSearchStarted _self;
  final $Res Function(CircleSearchStarted) _then;

/// Create a copy of CircleSearchEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? near = freezed,}) {
  return _then(CircleSearchStarted(
near: freezed == near ? _self.near : near // ignore: cast_nullable_to_non_nullable
as GeoPoint?,
  ));
}


}

/// @nodoc


class CircleSearchQueryChanged implements CircleSearchEvent {
  const CircleSearchQueryChanged(this.query);
  

 final  String query;

/// Create a copy of CircleSearchEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CircleSearchQueryChangedCopyWith<CircleSearchQueryChanged> get copyWith => _$CircleSearchQueryChangedCopyWithImpl<CircleSearchQueryChanged>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CircleSearchQueryChanged&&(identical(other.query, query) || other.query == query));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query);
}

@override
String toString() {
    return 'CircleSearchEvent.queryChanged(query: $query)';
}


}

/// @nodoc
abstract mixin class $CircleSearchQueryChangedCopyWith<$Res> implements $CircleSearchEventCopyWith<$Res> {
  factory $CircleSearchQueryChangedCopyWith(CircleSearchQueryChanged value, $Res Function(CircleSearchQueryChanged) _then) = _$CircleSearchQueryChangedCopyWithImpl;
@useResult
$Res call({
 String query
});




}
/// @nodoc
class _$CircleSearchQueryChangedCopyWithImpl<$Res>
    implements $CircleSearchQueryChangedCopyWith<$Res> {
  _$CircleSearchQueryChangedCopyWithImpl(this._self, this._then);

  final CircleSearchQueryChanged _self;
  final $Res Function(CircleSearchQueryChanged) _then;

/// Create a copy of CircleSearchEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? query = null,}) {
  return _then(CircleSearchQueryChanged(
null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$CircleSearchState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CircleSearchState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CircleSearchState()';
}


}

/// @nodoc
class $CircleSearchStateCopyWith<$Res>  {
$CircleSearchStateCopyWith(CircleSearchState _, $Res Function(CircleSearchState) __);
}


/// Adds pattern-matching-related methods to [CircleSearchState].
extension CircleSearchStatePatterns on CircleSearchState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( CircleSearchIdle value)?  idle,TResult Function( CircleSearchLoading value)?  loading,TResult Function( CircleSearchResults value)?  results,TResult Function( CircleSearchEmpty value)?  empty,TResult Function( CircleSearchFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case CircleSearchIdle() when idle != null:
return idle(_that);case CircleSearchLoading() when loading != null:
return loading(_that);case CircleSearchResults() when results != null:
return results(_that);case CircleSearchEmpty() when empty != null:
return empty(_that);case CircleSearchFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( CircleSearchIdle value)  idle,required TResult Function( CircleSearchLoading value)  loading,required TResult Function( CircleSearchResults value)  results,required TResult Function( CircleSearchEmpty value)  empty,required TResult Function( CircleSearchFailure value)  failure,}){
final _that = this;
switch (_that) {
case CircleSearchIdle():
return idle(_that);case CircleSearchLoading():
return loading(_that);case CircleSearchResults():
return results(_that);case CircleSearchEmpty():
return empty(_that);case CircleSearchFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( CircleSearchIdle value)?  idle,TResult? Function( CircleSearchLoading value)?  loading,TResult? Function( CircleSearchResults value)?  results,TResult? Function( CircleSearchEmpty value)?  empty,TResult? Function( CircleSearchFailure value)?  failure,}){
final _that = this;
switch (_that) {
case CircleSearchIdle() when idle != null:
return idle(_that);case CircleSearchLoading() when loading != null:
return loading(_that);case CircleSearchResults() when results != null:
return results(_that);case CircleSearchEmpty() when empty != null:
return empty(_that);case CircleSearchFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function()?  loading,TResult Function( List<Circle> items,  Set<String> myCircleIds)?  results,TResult Function( Set<String> myCircleIds)?  empty,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case CircleSearchIdle() when idle != null:
return idle();case CircleSearchLoading() when loading != null:
return loading();case CircleSearchResults() when results != null:
return results(_that.items,_that.myCircleIds);case CircleSearchEmpty() when empty != null:
return empty(_that.myCircleIds);case CircleSearchFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function()  loading,required TResult Function( List<Circle> items,  Set<String> myCircleIds)  results,required TResult Function( Set<String> myCircleIds)  empty,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case CircleSearchIdle():
return idle();case CircleSearchLoading():
return loading();case CircleSearchResults():
return results(_that.items,_that.myCircleIds);case CircleSearchEmpty():
return empty(_that.myCircleIds);case CircleSearchFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function()?  loading,TResult? Function( List<Circle> items,  Set<String> myCircleIds)?  results,TResult? Function( Set<String> myCircleIds)?  empty,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case CircleSearchIdle() when idle != null:
return idle();case CircleSearchLoading() when loading != null:
return loading();case CircleSearchResults() when results != null:
return results(_that.items,_that.myCircleIds);case CircleSearchEmpty() when empty != null:
return empty(_that.myCircleIds);case CircleSearchFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class CircleSearchIdle implements CircleSearchState {
  const CircleSearchIdle();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CircleSearchIdle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CircleSearchState.idle()';
}


}




/// @nodoc


class CircleSearchLoading implements CircleSearchState {
  const CircleSearchLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CircleSearchLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'CircleSearchState.loading()';
}


}




/// @nodoc


class CircleSearchResults implements CircleSearchState {
  const CircleSearchResults({required  List<Circle> items, required  Set<String> myCircleIds}): _items = items,_myCircleIds = myCircleIds;
  

 final  List<Circle> _items;
 List<Circle> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

 final  Set<String> _myCircleIds;
 Set<String> get myCircleIds {
  if (_myCircleIds is EqualUnmodifiableSetView) return _myCircleIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_myCircleIds);
}


/// Create a copy of CircleSearchState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CircleSearchResultsCopyWith<CircleSearchResults> get copyWith => _$CircleSearchResultsCopyWithImpl<CircleSearchResults>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CircleSearchResults&&const DeepCollectionEquality().equals(other.items, _items)&&const DeepCollectionEquality().equals(other.myCircleIds, _myCircleIds));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),const DeepCollectionEquality().hash(_myCircleIds));
}

@override
String toString() {
    return 'CircleSearchState.results(items: $items, myCircleIds: $myCircleIds)';
}


}

/// @nodoc
abstract mixin class $CircleSearchResultsCopyWith<$Res> implements $CircleSearchStateCopyWith<$Res> {
  factory $CircleSearchResultsCopyWith(CircleSearchResults value, $Res Function(CircleSearchResults) _then) = _$CircleSearchResultsCopyWithImpl;
@useResult
$Res call({
 List<Circle> items, Set<String> myCircleIds
});




}
/// @nodoc
class _$CircleSearchResultsCopyWithImpl<$Res>
    implements $CircleSearchResultsCopyWith<$Res> {
  _$CircleSearchResultsCopyWithImpl(this._self, this._then);

  final CircleSearchResults _self;
  final $Res Function(CircleSearchResults) _then;

/// Create a copy of CircleSearchState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? items = null,Object? myCircleIds = null,}) {
  return _then(CircleSearchResults(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<Circle>,myCircleIds: null == myCircleIds ? _self._myCircleIds : myCircleIds // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}


}

/// @nodoc


class CircleSearchEmpty implements CircleSearchState {
  const CircleSearchEmpty({required  Set<String> myCircleIds}): _myCircleIds = myCircleIds;
  

 final  Set<String> _myCircleIds;
 Set<String> get myCircleIds {
  if (_myCircleIds is EqualUnmodifiableSetView) return _myCircleIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_myCircleIds);
}


/// Create a copy of CircleSearchState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CircleSearchEmptyCopyWith<CircleSearchEmpty> get copyWith => _$CircleSearchEmptyCopyWithImpl<CircleSearchEmpty>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CircleSearchEmpty&&const DeepCollectionEquality().equals(other.myCircleIds, _myCircleIds));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_myCircleIds));
}

@override
String toString() {
    return 'CircleSearchState.empty(myCircleIds: $myCircleIds)';
}


}

/// @nodoc
abstract mixin class $CircleSearchEmptyCopyWith<$Res> implements $CircleSearchStateCopyWith<$Res> {
  factory $CircleSearchEmptyCopyWith(CircleSearchEmpty value, $Res Function(CircleSearchEmpty) _then) = _$CircleSearchEmptyCopyWithImpl;
@useResult
$Res call({
 Set<String> myCircleIds
});




}
/// @nodoc
class _$CircleSearchEmptyCopyWithImpl<$Res>
    implements $CircleSearchEmptyCopyWith<$Res> {
  _$CircleSearchEmptyCopyWithImpl(this._self, this._then);

  final CircleSearchEmpty _self;
  final $Res Function(CircleSearchEmpty) _then;

/// Create a copy of CircleSearchState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? myCircleIds = null,}) {
  return _then(CircleSearchEmpty(
myCircleIds: null == myCircleIds ? _self._myCircleIds : myCircleIds // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}


}

/// @nodoc


class CircleSearchFailure implements CircleSearchState {
  const CircleSearchFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of CircleSearchState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CircleSearchFailureCopyWith<CircleSearchFailure> get copyWith => _$CircleSearchFailureCopyWithImpl<CircleSearchFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CircleSearchFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'CircleSearchState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $CircleSearchFailureCopyWith<$Res> implements $CircleSearchStateCopyWith<$Res> {
  factory $CircleSearchFailureCopyWith(CircleSearchFailure value, $Res Function(CircleSearchFailure) _then) = _$CircleSearchFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$CircleSearchFailureCopyWithImpl<$Res>
    implements $CircleSearchFailureCopyWith<$Res> {
  _$CircleSearchFailureCopyWithImpl(this._self, this._then);

  final CircleSearchFailure _self;
  final $Res Function(CircleSearchFailure) _then;

/// Create a copy of CircleSearchState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(CircleSearchFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on

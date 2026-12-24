// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'inbox_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$InboxState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InboxState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'InboxState()';
}


}

/// @nodoc
class $InboxStateCopyWith<$Res>  {
$InboxStateCopyWith(InboxState _, $Res Function(InboxState) __);
}


/// Adds pattern-matching-related methods to [InboxState].
extension InboxStatePatterns on InboxState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( InboxInitial value)?  initial,TResult Function( InboxLoading value)?  loading,TResult Function( InboxEmpty value)?  empty,TResult Function( InboxLoaded value)?  loaded,TResult Function( InboxOffline value)?  offline,TResult Function( InboxError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case InboxInitial() when initial != null:
return initial(_that);case InboxLoading() when loading != null:
return loading(_that);case InboxEmpty() when empty != null:
return empty(_that);case InboxLoaded() when loaded != null:
return loaded(_that);case InboxOffline() when offline != null:
return offline(_that);case InboxError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( InboxInitial value)  initial,required TResult Function( InboxLoading value)  loading,required TResult Function( InboxEmpty value)  empty,required TResult Function( InboxLoaded value)  loaded,required TResult Function( InboxOffline value)  offline,required TResult Function( InboxError value)  error,}){
final _that = this;
switch (_that) {
case InboxInitial():
return initial(_that);case InboxLoading():
return loading(_that);case InboxEmpty():
return empty(_that);case InboxLoaded():
return loaded(_that);case InboxOffline():
return offline(_that);case InboxError():
return error(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( InboxInitial value)?  initial,TResult? Function( InboxLoading value)?  loading,TResult? Function( InboxEmpty value)?  empty,TResult? Function( InboxLoaded value)?  loaded,TResult? Function( InboxOffline value)?  offline,TResult? Function( InboxError value)?  error,}){
final _that = this;
switch (_that) {
case InboxInitial() when initial != null:
return initial(_that);case InboxLoading() when loading != null:
return loading(_that);case InboxEmpty() when empty != null:
return empty(_that);case InboxLoaded() when loaded != null:
return loaded(_that);case InboxOffline() when offline != null:
return offline(_that);case InboxError() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function()?  empty,TResult Function( List<InboxItem> items,  String? nextBefore,  bool isLoadingMore,  AppFailure? loadMoreFailure)?  loaded,TResult Function()?  offline,TResult Function( AppFailure failure)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case InboxInitial() when initial != null:
return initial();case InboxLoading() when loading != null:
return loading();case InboxEmpty() when empty != null:
return empty();case InboxLoaded() when loaded != null:
return loaded(_that.items,_that.nextBefore,_that.isLoadingMore,_that.loadMoreFailure);case InboxOffline() when offline != null:
return offline();case InboxError() when error != null:
return error(_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function()  empty,required TResult Function( List<InboxItem> items,  String? nextBefore,  bool isLoadingMore,  AppFailure? loadMoreFailure)  loaded,required TResult Function()  offline,required TResult Function( AppFailure failure)  error,}) {final _that = this;
switch (_that) {
case InboxInitial():
return initial();case InboxLoading():
return loading();case InboxEmpty():
return empty();case InboxLoaded():
return loaded(_that.items,_that.nextBefore,_that.isLoadingMore,_that.loadMoreFailure);case InboxOffline():
return offline();case InboxError():
return error(_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function()?  empty,TResult? Function( List<InboxItem> items,  String? nextBefore,  bool isLoadingMore,  AppFailure? loadMoreFailure)?  loaded,TResult? Function()?  offline,TResult? Function( AppFailure failure)?  error,}) {final _that = this;
switch (_that) {
case InboxInitial() when initial != null:
return initial();case InboxLoading() when loading != null:
return loading();case InboxEmpty() when empty != null:
return empty();case InboxLoaded() when loaded != null:
return loaded(_that.items,_that.nextBefore,_that.isLoadingMore,_that.loadMoreFailure);case InboxOffline() when offline != null:
return offline();case InboxError() when error != null:
return error(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class InboxInitial implements InboxState {
  const InboxInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InboxInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'InboxState.initial()';
}


}




/// @nodoc


class InboxLoading implements InboxState {
  const InboxLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InboxLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'InboxState.loading()';
}


}




/// @nodoc


class InboxEmpty implements InboxState {
  const InboxEmpty();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InboxEmpty);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'InboxState.empty()';
}


}




/// @nodoc


class InboxLoaded implements InboxState {
  const InboxLoaded({required  List<InboxItem> items, this.nextBefore, this.isLoadingMore = false, this.loadMoreFailure}): _items = items;
  

 final  List<InboxItem> _items;
 List<InboxItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

 final  String? nextBefore;
@JsonKey() final  bool isLoadingMore;
 final  AppFailure? loadMoreFailure;

/// Create a copy of InboxState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InboxLoadedCopyWith<InboxLoaded> get copyWith => _$InboxLoadedCopyWithImpl<InboxLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InboxLoaded&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.nextBefore, nextBefore) || other.nextBefore == nextBefore)&&(identical(other.isLoadingMore, isLoadingMore) || other.isLoadingMore == isLoadingMore)&&(identical(other.loadMoreFailure, loadMoreFailure) || other.loadMoreFailure == loadMoreFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),nextBefore,isLoadingMore,loadMoreFailure);
}

@override
String toString() {
    return 'InboxState.loaded(items: $items, nextBefore: $nextBefore, isLoadingMore: $isLoadingMore, loadMoreFailure: $loadMoreFailure)';
}


}

/// @nodoc
abstract mixin class $InboxLoadedCopyWith<$Res> implements $InboxStateCopyWith<$Res> {
  factory $InboxLoadedCopyWith(InboxLoaded value, $Res Function(InboxLoaded) _then) = _$InboxLoadedCopyWithImpl;
@useResult
$Res call({
 List<InboxItem> items, String? nextBefore, bool isLoadingMore, AppFailure? loadMoreFailure
});




}
/// @nodoc
class _$InboxLoadedCopyWithImpl<$Res>
    implements $InboxLoadedCopyWith<$Res> {
  _$InboxLoadedCopyWithImpl(this._self, this._then);

  final InboxLoaded _self;
  final $Res Function(InboxLoaded) _then;

/// Create a copy of InboxState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? items = null,Object? nextBefore = freezed,Object? isLoadingMore = null,Object? loadMoreFailure = freezed,}) {
  return _then(InboxLoaded(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<InboxItem>,nextBefore: freezed == nextBefore ? _self.nextBefore : nextBefore // ignore: cast_nullable_to_non_nullable
as String?,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,loadMoreFailure: freezed == loadMoreFailure ? _self.loadMoreFailure : loadMoreFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}


}

/// @nodoc


class InboxOffline implements InboxState {
  const InboxOffline();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InboxOffline);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'InboxState.offline()';
}


}




/// @nodoc


class InboxError implements InboxState {
  const InboxError(this.failure);
  

 final  AppFailure failure;

/// Create a copy of InboxState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InboxErrorCopyWith<InboxError> get copyWith => _$InboxErrorCopyWithImpl<InboxError>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InboxError&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'InboxState.error(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $InboxErrorCopyWith<$Res> implements $InboxStateCopyWith<$Res> {
  factory $InboxErrorCopyWith(InboxError value, $Res Function(InboxError) _then) = _$InboxErrorCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$InboxErrorCopyWithImpl<$Res>
    implements $InboxErrorCopyWith<$Res> {
  _$InboxErrorCopyWithImpl(this._self, this._then);

  final InboxError _self;
  final $Res Function(InboxError) _then;

/// Create a copy of InboxState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(InboxError(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on

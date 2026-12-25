// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'blocked_users_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BlockedUsersState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BlockedUsersState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BlockedUsersState()';
}


}

/// @nodoc
class $BlockedUsersStateCopyWith<$Res>  {
$BlockedUsersStateCopyWith(BlockedUsersState _, $Res Function(BlockedUsersState) __);
}


/// Adds pattern-matching-related methods to [BlockedUsersState].
extension BlockedUsersStatePatterns on BlockedUsersState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( BlockedUsersLoading value)?  loading,TResult Function( BlockedUsersLoaded value)?  loaded,TResult Function( BlockedUsersOffline value)?  offline,TResult Function( BlockedUsersError value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case BlockedUsersLoading() when loading != null:
return loading(_that);case BlockedUsersLoaded() when loaded != null:
return loaded(_that);case BlockedUsersOffline() when offline != null:
return offline(_that);case BlockedUsersError() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( BlockedUsersLoading value)  loading,required TResult Function( BlockedUsersLoaded value)  loaded,required TResult Function( BlockedUsersOffline value)  offline,required TResult Function( BlockedUsersError value)  error,}){
final _that = this;
switch (_that) {
case BlockedUsersLoading():
return loading(_that);case BlockedUsersLoaded():
return loaded(_that);case BlockedUsersOffline():
return offline(_that);case BlockedUsersError():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( BlockedUsersLoading value)?  loading,TResult? Function( BlockedUsersLoaded value)?  loaded,TResult? Function( BlockedUsersOffline value)?  offline,TResult? Function( BlockedUsersError value)?  error,}){
final _that = this;
switch (_that) {
case BlockedUsersLoading() when loading != null:
return loading(_that);case BlockedUsersLoaded() when loaded != null:
return loaded(_that);case BlockedUsersOffline() when offline != null:
return offline(_that);case BlockedUsersError() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( List<BlockedUser> users,  Set<String> unblocking,  BlockedUser? lastUnblocked,  AppFailure? actionFailure)?  loaded,TResult Function()?  offline,TResult Function( AppFailure failure)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case BlockedUsersLoading() when loading != null:
return loading();case BlockedUsersLoaded() when loaded != null:
return loaded(_that.users,_that.unblocking,_that.lastUnblocked,_that.actionFailure);case BlockedUsersOffline() when offline != null:
return offline();case BlockedUsersError() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( List<BlockedUser> users,  Set<String> unblocking,  BlockedUser? lastUnblocked,  AppFailure? actionFailure)  loaded,required TResult Function()  offline,required TResult Function( AppFailure failure)  error,}) {final _that = this;
switch (_that) {
case BlockedUsersLoading():
return loading();case BlockedUsersLoaded():
return loaded(_that.users,_that.unblocking,_that.lastUnblocked,_that.actionFailure);case BlockedUsersOffline():
return offline();case BlockedUsersError():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( List<BlockedUser> users,  Set<String> unblocking,  BlockedUser? lastUnblocked,  AppFailure? actionFailure)?  loaded,TResult? Function()?  offline,TResult? Function( AppFailure failure)?  error,}) {final _that = this;
switch (_that) {
case BlockedUsersLoading() when loading != null:
return loading();case BlockedUsersLoaded() when loaded != null:
return loaded(_that.users,_that.unblocking,_that.lastUnblocked,_that.actionFailure);case BlockedUsersOffline() when offline != null:
return offline();case BlockedUsersError() when error != null:
return error(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class BlockedUsersLoading implements BlockedUsersState {
  const BlockedUsersLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BlockedUsersLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BlockedUsersState.loading()';
}


}




/// @nodoc


class BlockedUsersLoaded implements BlockedUsersState {
  const BlockedUsersLoaded({required  List<BlockedUser> users,  Set<String> unblocking = const <String>{}, this.lastUnblocked, this.actionFailure}): _users = users,_unblocking = unblocking;
  

 final  List<BlockedUser> _users;
 List<BlockedUser> get users {
  if (_users is EqualUnmodifiableListView) return _users;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_users);
}

 final  Set<String> _unblocking;
@JsonKey() Set<String> get unblocking {
  if (_unblocking is EqualUnmodifiableSetView) return _unblocking;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_unblocking);
}

 final  BlockedUser? lastUnblocked;
 final  AppFailure? actionFailure;

/// Create a copy of BlockedUsersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BlockedUsersLoadedCopyWith<BlockedUsersLoaded> get copyWith => _$BlockedUsersLoadedCopyWithImpl<BlockedUsersLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BlockedUsersLoaded&&const DeepCollectionEquality().equals(other.users, _users)&&const DeepCollectionEquality().equals(other.unblocking, _unblocking)&&(identical(other.lastUnblocked, lastUnblocked) || other.lastUnblocked == lastUnblocked)&&(identical(other.actionFailure, actionFailure) || other.actionFailure == actionFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_users),const DeepCollectionEquality().hash(_unblocking),lastUnblocked,actionFailure);
}

@override
String toString() {
    return 'BlockedUsersState.loaded(users: $users, unblocking: $unblocking, lastUnblocked: $lastUnblocked, actionFailure: $actionFailure)';
}


}

/// @nodoc
abstract mixin class $BlockedUsersLoadedCopyWith<$Res> implements $BlockedUsersStateCopyWith<$Res> {
  factory $BlockedUsersLoadedCopyWith(BlockedUsersLoaded value, $Res Function(BlockedUsersLoaded) _then) = _$BlockedUsersLoadedCopyWithImpl;
@useResult
$Res call({
 List<BlockedUser> users, Set<String> unblocking, BlockedUser? lastUnblocked, AppFailure? actionFailure
});




}
/// @nodoc
class _$BlockedUsersLoadedCopyWithImpl<$Res>
    implements $BlockedUsersLoadedCopyWith<$Res> {
  _$BlockedUsersLoadedCopyWithImpl(this._self, this._then);

  final BlockedUsersLoaded _self;
  final $Res Function(BlockedUsersLoaded) _then;

/// Create a copy of BlockedUsersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? users = null,Object? unblocking = null,Object? lastUnblocked = freezed,Object? actionFailure = freezed,}) {
  return _then(BlockedUsersLoaded(
users: null == users ? _self._users : users // ignore: cast_nullable_to_non_nullable
as List<BlockedUser>,unblocking: null == unblocking ? _self._unblocking : unblocking // ignore: cast_nullable_to_non_nullable
as Set<String>,lastUnblocked: freezed == lastUnblocked ? _self.lastUnblocked : lastUnblocked // ignore: cast_nullable_to_non_nullable
as BlockedUser?,actionFailure: freezed == actionFailure ? _self.actionFailure : actionFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}


}

/// @nodoc


class BlockedUsersOffline implements BlockedUsersState {
  const BlockedUsersOffline();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BlockedUsersOffline);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BlockedUsersState.offline()';
}


}




/// @nodoc


class BlockedUsersError implements BlockedUsersState {
  const BlockedUsersError(this.failure);
  

 final  AppFailure failure;

/// Create a copy of BlockedUsersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BlockedUsersErrorCopyWith<BlockedUsersError> get copyWith => _$BlockedUsersErrorCopyWithImpl<BlockedUsersError>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BlockedUsersError&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'BlockedUsersState.error(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $BlockedUsersErrorCopyWith<$Res> implements $BlockedUsersStateCopyWith<$Res> {
  factory $BlockedUsersErrorCopyWith(BlockedUsersError value, $Res Function(BlockedUsersError) _then) = _$BlockedUsersErrorCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$BlockedUsersErrorCopyWithImpl<$Res>
    implements $BlockedUsersErrorCopyWith<$Res> {
  _$BlockedUsersErrorCopyWithImpl(this._self, this._then);

  final BlockedUsersError _self;
  final $Res Function(BlockedUsersError) _then;

/// Create a copy of BlockedUsersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(BlockedUsersError(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on

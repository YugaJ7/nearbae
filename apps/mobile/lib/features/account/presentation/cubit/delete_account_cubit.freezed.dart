// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'delete_account_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DeleteAccountState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteAccountState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DeleteAccountState()';
}


}

/// @nodoc
class $DeleteAccountStateCopyWith<$Res>  {
$DeleteAccountStateCopyWith(DeleteAccountState _, $Res Function(DeleteAccountState) __);
}


/// Adds pattern-matching-related methods to [DeleteAccountState].
extension DeleteAccountStatePatterns on DeleteAccountState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( DeleteAccountIdle value)?  idle,TResult Function( DeleteAccountDeleting value)?  deleting,TResult Function( DeleteAccountDeleted value)?  deleted,TResult Function( DeleteAccountFailed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case DeleteAccountIdle() when idle != null:
return idle(_that);case DeleteAccountDeleting() when deleting != null:
return deleting(_that);case DeleteAccountDeleted() when deleted != null:
return deleted(_that);case DeleteAccountFailed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( DeleteAccountIdle value)  idle,required TResult Function( DeleteAccountDeleting value)  deleting,required TResult Function( DeleteAccountDeleted value)  deleted,required TResult Function( DeleteAccountFailed value)  failed,}){
final _that = this;
switch (_that) {
case DeleteAccountIdle():
return idle(_that);case DeleteAccountDeleting():
return deleting(_that);case DeleteAccountDeleted():
return deleted(_that);case DeleteAccountFailed():
return failed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( DeleteAccountIdle value)?  idle,TResult? Function( DeleteAccountDeleting value)?  deleting,TResult? Function( DeleteAccountDeleted value)?  deleted,TResult? Function( DeleteAccountFailed value)?  failed,}){
final _that = this;
switch (_that) {
case DeleteAccountIdle() when idle != null:
return idle(_that);case DeleteAccountDeleting() when deleting != null:
return deleting(_that);case DeleteAccountDeleted() when deleted != null:
return deleted(_that);case DeleteAccountFailed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function()?  deleting,TResult Function()?  deleted,TResult Function( AppFailure failure)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case DeleteAccountIdle() when idle != null:
return idle();case DeleteAccountDeleting() when deleting != null:
return deleting();case DeleteAccountDeleted() when deleted != null:
return deleted();case DeleteAccountFailed() when failed != null:
return failed(_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function()  deleting,required TResult Function()  deleted,required TResult Function( AppFailure failure)  failed,}) {final _that = this;
switch (_that) {
case DeleteAccountIdle():
return idle();case DeleteAccountDeleting():
return deleting();case DeleteAccountDeleted():
return deleted();case DeleteAccountFailed():
return failed(_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function()?  deleting,TResult? Function()?  deleted,TResult? Function( AppFailure failure)?  failed,}) {final _that = this;
switch (_that) {
case DeleteAccountIdle() when idle != null:
return idle();case DeleteAccountDeleting() when deleting != null:
return deleting();case DeleteAccountDeleted() when deleted != null:
return deleted();case DeleteAccountFailed() when failed != null:
return failed(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class DeleteAccountIdle implements DeleteAccountState {
  const DeleteAccountIdle();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteAccountIdle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DeleteAccountState.idle()';
}


}




/// @nodoc


class DeleteAccountDeleting implements DeleteAccountState {
  const DeleteAccountDeleting();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteAccountDeleting);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DeleteAccountState.deleting()';
}


}




/// @nodoc


class DeleteAccountDeleted implements DeleteAccountState {
  const DeleteAccountDeleted();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteAccountDeleted);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DeleteAccountState.deleted()';
}


}




/// @nodoc


class DeleteAccountFailed implements DeleteAccountState {
  const DeleteAccountFailed(this.failure);
  

 final  AppFailure failure;

/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeleteAccountFailedCopyWith<DeleteAccountFailed> get copyWith => _$DeleteAccountFailedCopyWithImpl<DeleteAccountFailed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DeleteAccountFailed&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'DeleteAccountState.failed(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $DeleteAccountFailedCopyWith<$Res> implements $DeleteAccountStateCopyWith<$Res> {
  factory $DeleteAccountFailedCopyWith(DeleteAccountFailed value, $Res Function(DeleteAccountFailed) _then) = _$DeleteAccountFailedCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$DeleteAccountFailedCopyWithImpl<$Res>
    implements $DeleteAccountFailedCopyWith<$Res> {
  _$DeleteAccountFailedCopyWithImpl(this._self, this._then);

  final DeleteAccountFailed _self;
  final $Res Function(DeleteAccountFailed) _then;

/// Create a copy of DeleteAccountState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(DeleteAccountFailed(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on

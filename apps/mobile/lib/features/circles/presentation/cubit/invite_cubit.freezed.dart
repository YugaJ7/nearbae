// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'invite_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$InviteState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InviteState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'InviteState()';
}


}

/// @nodoc
class $InviteStateCopyWith<$Res>  {
$InviteStateCopyWith(InviteState _, $Res Function(InviteState) __);
}


/// Adds pattern-matching-related methods to [InviteState].
extension InviteStatePatterns on InviteState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( InviteIdle value)?  idle,TResult Function( InviteLoading value)?  loading,TResult Function( InviteLoaded value)?  loaded,TResult Function( InviteFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case InviteIdle() when idle != null:
return idle(_that);case InviteLoading() when loading != null:
return loading(_that);case InviteLoaded() when loaded != null:
return loaded(_that);case InviteFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( InviteIdle value)  idle,required TResult Function( InviteLoading value)  loading,required TResult Function( InviteLoaded value)  loaded,required TResult Function( InviteFailure value)  failure,}){
final _that = this;
switch (_that) {
case InviteIdle():
return idle(_that);case InviteLoading():
return loading(_that);case InviteLoaded():
return loaded(_that);case InviteFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( InviteIdle value)?  idle,TResult? Function( InviteLoading value)?  loading,TResult? Function( InviteLoaded value)?  loaded,TResult? Function( InviteFailure value)?  failure,}){
final _that = this;
switch (_that) {
case InviteIdle() when idle != null:
return idle(_that);case InviteLoading() when loading != null:
return loading(_that);case InviteLoaded() when loaded != null:
return loaded(_that);case InviteFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function()?  loading,TResult Function( InviteLink link)?  loaded,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case InviteIdle() when idle != null:
return idle();case InviteLoading() when loading != null:
return loading();case InviteLoaded() when loaded != null:
return loaded(_that.link);case InviteFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function()  loading,required TResult Function( InviteLink link)  loaded,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case InviteIdle():
return idle();case InviteLoading():
return loading();case InviteLoaded():
return loaded(_that.link);case InviteFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function()?  loading,TResult? Function( InviteLink link)?  loaded,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case InviteIdle() when idle != null:
return idle();case InviteLoading() when loading != null:
return loading();case InviteLoaded() when loaded != null:
return loaded(_that.link);case InviteFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class InviteIdle extends InviteState {
  const InviteIdle(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InviteIdle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'InviteState.idle()';
}


}




/// @nodoc


class InviteLoading extends InviteState {
  const InviteLoading(): super._();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InviteLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'InviteState.loading()';
}


}




/// @nodoc


class InviteLoaded extends InviteState {
  const InviteLoaded(this.link): super._();
  

 final  InviteLink link;

/// Create a copy of InviteState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InviteLoadedCopyWith<InviteLoaded> get copyWith => _$InviteLoadedCopyWithImpl<InviteLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InviteLoaded&&(identical(other.link, link) || other.link == link));
}


@override
int get hashCode {
    return Object.hash(runtimeType,link);
}

@override
String toString() {
    return 'InviteState.loaded(link: $link)';
}


}

/// @nodoc
abstract mixin class $InviteLoadedCopyWith<$Res> implements $InviteStateCopyWith<$Res> {
  factory $InviteLoadedCopyWith(InviteLoaded value, $Res Function(InviteLoaded) _then) = _$InviteLoadedCopyWithImpl;
@useResult
$Res call({
 InviteLink link
});


$InviteLinkCopyWith<$Res> get link;

}
/// @nodoc
class _$InviteLoadedCopyWithImpl<$Res>
    implements $InviteLoadedCopyWith<$Res> {
  _$InviteLoadedCopyWithImpl(this._self, this._then);

  final InviteLoaded _self;
  final $Res Function(InviteLoaded) _then;

/// Create a copy of InviteState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? link = null,}) {
  return _then(InviteLoaded(
null == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as InviteLink,
  ));
}

/// Create a copy of InviteState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InviteLinkCopyWith<$Res> get link {
  
  return $InviteLinkCopyWith<$Res>(_self.link, (value) {
    return _then(_self.copyWith(link: value));
  });
}
}

/// @nodoc


class InviteFailure extends InviteState {
  const InviteFailure(this.failure): super._();
  

 final  AppFailure failure;

/// Create a copy of InviteState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InviteFailureCopyWith<InviteFailure> get copyWith => _$InviteFailureCopyWithImpl<InviteFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is InviteFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'InviteState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $InviteFailureCopyWith<$Res> implements $InviteStateCopyWith<$Res> {
  factory $InviteFailureCopyWith(InviteFailure value, $Res Function(InviteFailure) _then) = _$InviteFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$InviteFailureCopyWithImpl<$Res>
    implements $InviteFailureCopyWith<$Res> {
  _$InviteFailureCopyWithImpl(this._self, this._then);

  final InviteFailure _self;
  final $Res Function(InviteFailure) _then;

/// Create a copy of InviteState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(InviteFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on

// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'incoming_request_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$IncomingRequestState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is IncomingRequestState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'IncomingRequestState()';
}


}

/// @nodoc
class $IncomingRequestStateCopyWith<$Res>  {
$IncomingRequestStateCopyWith(IncomingRequestState _, $Res Function(IncomingRequestState) __);
}


/// Adds pattern-matching-related methods to [IncomingRequestState].
extension IncomingRequestStatePatterns on IncomingRequestState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( IncomingRequestInitial value)?  initial,TResult Function( IncomingRequestLoading value)?  loading,TResult Function( IncomingRequestLoaded value)?  loaded,TResult Function( IncomingRequestAccepted value)?  accepted,TResult Function( IncomingRequestDeclined value)?  declined,TResult Function( IncomingRequestExpired value)?  expired,TResult Function( IncomingRequestFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case IncomingRequestInitial() when initial != null:
return initial(_that);case IncomingRequestLoading() when loading != null:
return loading(_that);case IncomingRequestLoaded() when loaded != null:
return loaded(_that);case IncomingRequestAccepted() when accepted != null:
return accepted(_that);case IncomingRequestDeclined() when declined != null:
return declined(_that);case IncomingRequestExpired() when expired != null:
return expired(_that);case IncomingRequestFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( IncomingRequestInitial value)  initial,required TResult Function( IncomingRequestLoading value)  loading,required TResult Function( IncomingRequestLoaded value)  loaded,required TResult Function( IncomingRequestAccepted value)  accepted,required TResult Function( IncomingRequestDeclined value)  declined,required TResult Function( IncomingRequestExpired value)  expired,required TResult Function( IncomingRequestFailure value)  failure,}){
final _that = this;
switch (_that) {
case IncomingRequestInitial():
return initial(_that);case IncomingRequestLoading():
return loading(_that);case IncomingRequestLoaded():
return loaded(_that);case IncomingRequestAccepted():
return accepted(_that);case IncomingRequestDeclined():
return declined(_that);case IncomingRequestExpired():
return expired(_that);case IncomingRequestFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( IncomingRequestInitial value)?  initial,TResult? Function( IncomingRequestLoading value)?  loading,TResult? Function( IncomingRequestLoaded value)?  loaded,TResult? Function( IncomingRequestAccepted value)?  accepted,TResult? Function( IncomingRequestDeclined value)?  declined,TResult? Function( IncomingRequestExpired value)?  expired,TResult? Function( IncomingRequestFailure value)?  failure,}){
final _that = this;
switch (_that) {
case IncomingRequestInitial() when initial != null:
return initial(_that);case IncomingRequestLoading() when loading != null:
return loading(_that);case IncomingRequestLoaded() when loaded != null:
return loaded(_that);case IncomingRequestAccepted() when accepted != null:
return accepted(_that);case IncomingRequestDeclined() when declined != null:
return declined(_that);case IncomingRequestExpired() when expired != null:
return expired(_that);case IncomingRequestFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function( JoinRequest request,  Duration remaining,  bool isActing,  AppFailure? actionFailure)?  loaded,TResult Function( String groupId,  bool isNew)?  accepted,TResult Function()?  declined,TResult Function()?  expired,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case IncomingRequestInitial() when initial != null:
return initial();case IncomingRequestLoading() when loading != null:
return loading();case IncomingRequestLoaded() when loaded != null:
return loaded(_that.request,_that.remaining,_that.isActing,_that.actionFailure);case IncomingRequestAccepted() when accepted != null:
return accepted(_that.groupId,_that.isNew);case IncomingRequestDeclined() when declined != null:
return declined();case IncomingRequestExpired() when expired != null:
return expired();case IncomingRequestFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function( JoinRequest request,  Duration remaining,  bool isActing,  AppFailure? actionFailure)  loaded,required TResult Function( String groupId,  bool isNew)  accepted,required TResult Function()  declined,required TResult Function()  expired,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case IncomingRequestInitial():
return initial();case IncomingRequestLoading():
return loading();case IncomingRequestLoaded():
return loaded(_that.request,_that.remaining,_that.isActing,_that.actionFailure);case IncomingRequestAccepted():
return accepted(_that.groupId,_that.isNew);case IncomingRequestDeclined():
return declined();case IncomingRequestExpired():
return expired();case IncomingRequestFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function( JoinRequest request,  Duration remaining,  bool isActing,  AppFailure? actionFailure)?  loaded,TResult? Function( String groupId,  bool isNew)?  accepted,TResult? Function()?  declined,TResult? Function()?  expired,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case IncomingRequestInitial() when initial != null:
return initial();case IncomingRequestLoading() when loading != null:
return loading();case IncomingRequestLoaded() when loaded != null:
return loaded(_that.request,_that.remaining,_that.isActing,_that.actionFailure);case IncomingRequestAccepted() when accepted != null:
return accepted(_that.groupId,_that.isNew);case IncomingRequestDeclined() when declined != null:
return declined();case IncomingRequestExpired() when expired != null:
return expired();case IncomingRequestFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class IncomingRequestInitial implements IncomingRequestState {
  const IncomingRequestInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is IncomingRequestInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'IncomingRequestState.initial()';
}


}




/// @nodoc


class IncomingRequestLoading implements IncomingRequestState {
  const IncomingRequestLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is IncomingRequestLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'IncomingRequestState.loading()';
}


}




/// @nodoc


class IncomingRequestLoaded implements IncomingRequestState {
  const IncomingRequestLoaded({required this.request, required this.remaining, this.isActing = false, this.actionFailure});
  

 final  JoinRequest request;
 final  Duration remaining;
@JsonKey() final  bool isActing;
 final  AppFailure? actionFailure;

/// Create a copy of IncomingRequestState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IncomingRequestLoadedCopyWith<IncomingRequestLoaded> get copyWith => _$IncomingRequestLoadedCopyWithImpl<IncomingRequestLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is IncomingRequestLoaded&&(identical(other.request, request) || other.request == request)&&(identical(other.remaining, remaining) || other.remaining == remaining)&&(identical(other.isActing, isActing) || other.isActing == isActing)&&(identical(other.actionFailure, actionFailure) || other.actionFailure == actionFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,request,remaining,isActing,actionFailure);
}

@override
String toString() {
    return 'IncomingRequestState.loaded(request: $request, remaining: $remaining, isActing: $isActing, actionFailure: $actionFailure)';
}


}

/// @nodoc
abstract mixin class $IncomingRequestLoadedCopyWith<$Res> implements $IncomingRequestStateCopyWith<$Res> {
  factory $IncomingRequestLoadedCopyWith(IncomingRequestLoaded value, $Res Function(IncomingRequestLoaded) _then) = _$IncomingRequestLoadedCopyWithImpl;
@useResult
$Res call({
 JoinRequest request, Duration remaining, bool isActing, AppFailure? actionFailure
});


$JoinRequestCopyWith<$Res> get request;

}
/// @nodoc
class _$IncomingRequestLoadedCopyWithImpl<$Res>
    implements $IncomingRequestLoadedCopyWith<$Res> {
  _$IncomingRequestLoadedCopyWithImpl(this._self, this._then);

  final IncomingRequestLoaded _self;
  final $Res Function(IncomingRequestLoaded) _then;

/// Create a copy of IncomingRequestState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? request = null,Object? remaining = null,Object? isActing = null,Object? actionFailure = freezed,}) {
  return _then(IncomingRequestLoaded(
request: null == request ? _self.request : request // ignore: cast_nullable_to_non_nullable
as JoinRequest,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as Duration,isActing: null == isActing ? _self.isActing : isActing // ignore: cast_nullable_to_non_nullable
as bool,actionFailure: freezed == actionFailure ? _self.actionFailure : actionFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

/// Create a copy of IncomingRequestState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$JoinRequestCopyWith<$Res> get request {
  
  return $JoinRequestCopyWith<$Res>(_self.request, (value) {
    return _then(_self.copyWith(request: value));
  });
}
}

/// @nodoc


class IncomingRequestAccepted implements IncomingRequestState {
  const IncomingRequestAccepted({required this.groupId, this.isNew = true});
  

 final  String groupId;
@JsonKey() final  bool isNew;

/// Create a copy of IncomingRequestState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IncomingRequestAcceptedCopyWith<IncomingRequestAccepted> get copyWith => _$IncomingRequestAcceptedCopyWithImpl<IncomingRequestAccepted>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is IncomingRequestAccepted&&(identical(other.groupId, groupId) || other.groupId == groupId)&&(identical(other.isNew, isNew) || other.isNew == isNew));
}


@override
int get hashCode {
    return Object.hash(runtimeType,groupId,isNew);
}

@override
String toString() {
    return 'IncomingRequestState.accepted(groupId: $groupId, isNew: $isNew)';
}


}

/// @nodoc
abstract mixin class $IncomingRequestAcceptedCopyWith<$Res> implements $IncomingRequestStateCopyWith<$Res> {
  factory $IncomingRequestAcceptedCopyWith(IncomingRequestAccepted value, $Res Function(IncomingRequestAccepted) _then) = _$IncomingRequestAcceptedCopyWithImpl;
@useResult
$Res call({
 String groupId, bool isNew
});




}
/// @nodoc
class _$IncomingRequestAcceptedCopyWithImpl<$Res>
    implements $IncomingRequestAcceptedCopyWith<$Res> {
  _$IncomingRequestAcceptedCopyWithImpl(this._self, this._then);

  final IncomingRequestAccepted _self;
  final $Res Function(IncomingRequestAccepted) _then;

/// Create a copy of IncomingRequestState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? groupId = null,Object? isNew = null,}) {
  return _then(IncomingRequestAccepted(
groupId: null == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String,isNew: null == isNew ? _self.isNew : isNew // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class IncomingRequestDeclined implements IncomingRequestState {
  const IncomingRequestDeclined();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is IncomingRequestDeclined);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'IncomingRequestState.declined()';
}


}




/// @nodoc


class IncomingRequestExpired implements IncomingRequestState {
  const IncomingRequestExpired();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is IncomingRequestExpired);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'IncomingRequestState.expired()';
}


}




/// @nodoc


class IncomingRequestFailure implements IncomingRequestState {
  const IncomingRequestFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of IncomingRequestState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IncomingRequestFailureCopyWith<IncomingRequestFailure> get copyWith => _$IncomingRequestFailureCopyWithImpl<IncomingRequestFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is IncomingRequestFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'IncomingRequestState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $IncomingRequestFailureCopyWith<$Res> implements $IncomingRequestStateCopyWith<$Res> {
  factory $IncomingRequestFailureCopyWith(IncomingRequestFailure value, $Res Function(IncomingRequestFailure) _then) = _$IncomingRequestFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$IncomingRequestFailureCopyWithImpl<$Res>
    implements $IncomingRequestFailureCopyWith<$Res> {
  _$IncomingRequestFailureCopyWithImpl(this._self, this._then);

  final IncomingRequestFailure _self;
  final $Res Function(IncomingRequestFailure) _then;

/// Create a copy of IncomingRequestState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(IncomingRequestFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on

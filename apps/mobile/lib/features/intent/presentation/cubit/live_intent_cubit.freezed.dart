// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'live_intent_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LiveIntentState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LiveIntentState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LiveIntentState()';
}


}

/// @nodoc
class $LiveIntentStateCopyWith<$Res>  {
$LiveIntentStateCopyWith(LiveIntentState _, $Res Function(LiveIntentState) __);
}


/// Adds pattern-matching-related methods to [LiveIntentState].
extension LiveIntentStatePatterns on LiveIntentState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( LiveIntentInitial value)?  initial,TResult Function( LiveIntentLoading value)?  loading,TResult Function( LiveIntentNone value)?  none,TResult Function( LiveIntentActive value)?  active,TResult Function( LiveIntentEnded value)?  ended,TResult Function( LiveIntentOffline value)?  offline,TResult Function( LiveIntentServerWaking value)?  serverWaking,TResult Function( LiveIntentBlocked value)?  blocked,TResult Function( LiveIntentFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case LiveIntentInitial() when initial != null:
return initial(_that);case LiveIntentLoading() when loading != null:
return loading(_that);case LiveIntentNone() when none != null:
return none(_that);case LiveIntentActive() when active != null:
return active(_that);case LiveIntentEnded() when ended != null:
return ended(_that);case LiveIntentOffline() when offline != null:
return offline(_that);case LiveIntentServerWaking() when serverWaking != null:
return serverWaking(_that);case LiveIntentBlocked() when blocked != null:
return blocked(_that);case LiveIntentFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( LiveIntentInitial value)  initial,required TResult Function( LiveIntentLoading value)  loading,required TResult Function( LiveIntentNone value)  none,required TResult Function( LiveIntentActive value)  active,required TResult Function( LiveIntentEnded value)  ended,required TResult Function( LiveIntentOffline value)  offline,required TResult Function( LiveIntentServerWaking value)  serverWaking,required TResult Function( LiveIntentBlocked value)  blocked,required TResult Function( LiveIntentFailure value)  failure,}){
final _that = this;
switch (_that) {
case LiveIntentInitial():
return initial(_that);case LiveIntentLoading():
return loading(_that);case LiveIntentNone():
return none(_that);case LiveIntentActive():
return active(_that);case LiveIntentEnded():
return ended(_that);case LiveIntentOffline():
return offline(_that);case LiveIntentServerWaking():
return serverWaking(_that);case LiveIntentBlocked():
return blocked(_that);case LiveIntentFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( LiveIntentInitial value)?  initial,TResult? Function( LiveIntentLoading value)?  loading,TResult? Function( LiveIntentNone value)?  none,TResult? Function( LiveIntentActive value)?  active,TResult? Function( LiveIntentEnded value)?  ended,TResult? Function( LiveIntentOffline value)?  offline,TResult? Function( LiveIntentServerWaking value)?  serverWaking,TResult? Function( LiveIntentBlocked value)?  blocked,TResult? Function( LiveIntentFailure value)?  failure,}){
final _that = this;
switch (_that) {
case LiveIntentInitial() when initial != null:
return initial(_that);case LiveIntentLoading() when loading != null:
return loading(_that);case LiveIntentNone() when none != null:
return none(_that);case LiveIntentActive() when active != null:
return active(_that);case LiveIntentEnded() when ended != null:
return ended(_that);case LiveIntentOffline() when offline != null:
return offline(_that);case LiveIntentServerWaking() when serverWaking != null:
return serverWaking(_that);case LiveIntentBlocked() when blocked != null:
return blocked(_that);case LiveIntentFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  initial,TResult Function()?  loading,TResult Function()?  none,TResult Function( LiveIntent intent,  Duration timeLeft,  int? expiringMinutesLeft,  bool isActing,  AppFailure? actionFailure)?  active,TResult Function( LiveIntentEndReason reason,  LiveIntent? intent,  String? groupId)?  ended,TResult Function()?  offline,TResult Function()?  serverWaking,TResult Function( LiveIntentBlockedReason reason)?  blocked,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case LiveIntentInitial() when initial != null:
return initial();case LiveIntentLoading() when loading != null:
return loading();case LiveIntentNone() when none != null:
return none();case LiveIntentActive() when active != null:
return active(_that.intent,_that.timeLeft,_that.expiringMinutesLeft,_that.isActing,_that.actionFailure);case LiveIntentEnded() when ended != null:
return ended(_that.reason,_that.intent,_that.groupId);case LiveIntentOffline() when offline != null:
return offline();case LiveIntentServerWaking() when serverWaking != null:
return serverWaking();case LiveIntentBlocked() when blocked != null:
return blocked(_that.reason);case LiveIntentFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  initial,required TResult Function()  loading,required TResult Function()  none,required TResult Function( LiveIntent intent,  Duration timeLeft,  int? expiringMinutesLeft,  bool isActing,  AppFailure? actionFailure)  active,required TResult Function( LiveIntentEndReason reason,  LiveIntent? intent,  String? groupId)  ended,required TResult Function()  offline,required TResult Function()  serverWaking,required TResult Function( LiveIntentBlockedReason reason)  blocked,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case LiveIntentInitial():
return initial();case LiveIntentLoading():
return loading();case LiveIntentNone():
return none();case LiveIntentActive():
return active(_that.intent,_that.timeLeft,_that.expiringMinutesLeft,_that.isActing,_that.actionFailure);case LiveIntentEnded():
return ended(_that.reason,_that.intent,_that.groupId);case LiveIntentOffline():
return offline();case LiveIntentServerWaking():
return serverWaking();case LiveIntentBlocked():
return blocked(_that.reason);case LiveIntentFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  initial,TResult? Function()?  loading,TResult? Function()?  none,TResult? Function( LiveIntent intent,  Duration timeLeft,  int? expiringMinutesLeft,  bool isActing,  AppFailure? actionFailure)?  active,TResult? Function( LiveIntentEndReason reason,  LiveIntent? intent,  String? groupId)?  ended,TResult? Function()?  offline,TResult? Function()?  serverWaking,TResult? Function( LiveIntentBlockedReason reason)?  blocked,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case LiveIntentInitial() when initial != null:
return initial();case LiveIntentLoading() when loading != null:
return loading();case LiveIntentNone() when none != null:
return none();case LiveIntentActive() when active != null:
return active(_that.intent,_that.timeLeft,_that.expiringMinutesLeft,_that.isActing,_that.actionFailure);case LiveIntentEnded() when ended != null:
return ended(_that.reason,_that.intent,_that.groupId);case LiveIntentOffline() when offline != null:
return offline();case LiveIntentServerWaking() when serverWaking != null:
return serverWaking();case LiveIntentBlocked() when blocked != null:
return blocked(_that.reason);case LiveIntentFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class LiveIntentInitial implements LiveIntentState {
  const LiveIntentInitial();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LiveIntentInitial);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LiveIntentState.initial()';
}


}




/// @nodoc


class LiveIntentLoading implements LiveIntentState {
  const LiveIntentLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LiveIntentLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LiveIntentState.loading()';
}


}




/// @nodoc


class LiveIntentNone implements LiveIntentState {
  const LiveIntentNone();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LiveIntentNone);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LiveIntentState.none()';
}


}




/// @nodoc


class LiveIntentActive implements LiveIntentState {
  const LiveIntentActive({required this.intent, required this.timeLeft, this.expiringMinutesLeft, this.isActing = false, this.actionFailure});
  

 final  LiveIntent intent;
 final  Duration timeLeft;
 final  int? expiringMinutesLeft;
@JsonKey() final  bool isActing;
/// Last `stop()`/`renew()` failure that did not end the intent (offline,
/// server waking, …). The strip and countdown stay; the page shows it.
 final  AppFailure? actionFailure;

/// Create a copy of LiveIntentState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LiveIntentActiveCopyWith<LiveIntentActive> get copyWith => _$LiveIntentActiveCopyWithImpl<LiveIntentActive>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LiveIntentActive&&(identical(other.intent, intent) || other.intent == intent)&&(identical(other.timeLeft, timeLeft) || other.timeLeft == timeLeft)&&(identical(other.expiringMinutesLeft, expiringMinutesLeft) || other.expiringMinutesLeft == expiringMinutesLeft)&&(identical(other.isActing, isActing) || other.isActing == isActing)&&(identical(other.actionFailure, actionFailure) || other.actionFailure == actionFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,intent,timeLeft,expiringMinutesLeft,isActing,actionFailure);
}

@override
String toString() {
    return 'LiveIntentState.active(intent: $intent, timeLeft: $timeLeft, expiringMinutesLeft: $expiringMinutesLeft, isActing: $isActing, actionFailure: $actionFailure)';
}


}

/// @nodoc
abstract mixin class $LiveIntentActiveCopyWith<$Res> implements $LiveIntentStateCopyWith<$Res> {
  factory $LiveIntentActiveCopyWith(LiveIntentActive value, $Res Function(LiveIntentActive) _then) = _$LiveIntentActiveCopyWithImpl;
@useResult
$Res call({
 LiveIntent intent, Duration timeLeft, int? expiringMinutesLeft, bool isActing, AppFailure? actionFailure
});


$LiveIntentCopyWith<$Res> get intent;

}
/// @nodoc
class _$LiveIntentActiveCopyWithImpl<$Res>
    implements $LiveIntentActiveCopyWith<$Res> {
  _$LiveIntentActiveCopyWithImpl(this._self, this._then);

  final LiveIntentActive _self;
  final $Res Function(LiveIntentActive) _then;

/// Create a copy of LiveIntentState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? intent = null,Object? timeLeft = null,Object? expiringMinutesLeft = freezed,Object? isActing = null,Object? actionFailure = freezed,}) {
  return _then(LiveIntentActive(
intent: null == intent ? _self.intent : intent // ignore: cast_nullable_to_non_nullable
as LiveIntent,timeLeft: null == timeLeft ? _self.timeLeft : timeLeft // ignore: cast_nullable_to_non_nullable
as Duration,expiringMinutesLeft: freezed == expiringMinutesLeft ? _self.expiringMinutesLeft : expiringMinutesLeft // ignore: cast_nullable_to_non_nullable
as int?,isActing: null == isActing ? _self.isActing : isActing // ignore: cast_nullable_to_non_nullable
as bool,actionFailure: freezed == actionFailure ? _self.actionFailure : actionFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

/// Create a copy of LiveIntentState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LiveIntentCopyWith<$Res> get intent {
  
  return $LiveIntentCopyWith<$Res>(_self.intent, (value) {
    return _then(_self.copyWith(intent: value));
  });
}
}

/// @nodoc


class LiveIntentEnded implements LiveIntentState {
  const LiveIntentEnded({required this.reason, this.intent, this.groupId});
  

 final  LiveIntentEndReason reason;
 final  LiveIntent? intent;
 final  String? groupId;

/// Create a copy of LiveIntentState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LiveIntentEndedCopyWith<LiveIntentEnded> get copyWith => _$LiveIntentEndedCopyWithImpl<LiveIntentEnded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LiveIntentEnded&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.intent, intent) || other.intent == intent)&&(identical(other.groupId, groupId) || other.groupId == groupId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason,intent,groupId);
}

@override
String toString() {
    return 'LiveIntentState.ended(reason: $reason, intent: $intent, groupId: $groupId)';
}


}

/// @nodoc
abstract mixin class $LiveIntentEndedCopyWith<$Res> implements $LiveIntentStateCopyWith<$Res> {
  factory $LiveIntentEndedCopyWith(LiveIntentEnded value, $Res Function(LiveIntentEnded) _then) = _$LiveIntentEndedCopyWithImpl;
@useResult
$Res call({
 LiveIntentEndReason reason, LiveIntent? intent, String? groupId
});


$LiveIntentCopyWith<$Res>? get intent;

}
/// @nodoc
class _$LiveIntentEndedCopyWithImpl<$Res>
    implements $LiveIntentEndedCopyWith<$Res> {
  _$LiveIntentEndedCopyWithImpl(this._self, this._then);

  final LiveIntentEnded _self;
  final $Res Function(LiveIntentEnded) _then;

/// Create a copy of LiveIntentState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reason = null,Object? intent = freezed,Object? groupId = freezed,}) {
  return _then(LiveIntentEnded(
reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as LiveIntentEndReason,intent: freezed == intent ? _self.intent : intent // ignore: cast_nullable_to_non_nullable
as LiveIntent?,groupId: freezed == groupId ? _self.groupId : groupId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of LiveIntentState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LiveIntentCopyWith<$Res>? get intent {
    if (_self.intent == null) {
    return null;
  }

  return $LiveIntentCopyWith<$Res>(_self.intent!, (value) {
    return _then(_self.copyWith(intent: value));
  });
}
}

/// @nodoc


class LiveIntentOffline implements LiveIntentState {
  const LiveIntentOffline();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LiveIntentOffline);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LiveIntentState.offline()';
}


}




/// @nodoc


class LiveIntentServerWaking implements LiveIntentState {
  const LiveIntentServerWaking();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LiveIntentServerWaking);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LiveIntentState.serverWaking()';
}


}




/// @nodoc


class LiveIntentBlocked implements LiveIntentState {
  const LiveIntentBlocked(this.reason);
  

 final  LiveIntentBlockedReason reason;

/// Create a copy of LiveIntentState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LiveIntentBlockedCopyWith<LiveIntentBlocked> get copyWith => _$LiveIntentBlockedCopyWithImpl<LiveIntentBlocked>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LiveIntentBlocked&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason);
}

@override
String toString() {
    return 'LiveIntentState.blocked(reason: $reason)';
}


}

/// @nodoc
abstract mixin class $LiveIntentBlockedCopyWith<$Res> implements $LiveIntentStateCopyWith<$Res> {
  factory $LiveIntentBlockedCopyWith(LiveIntentBlocked value, $Res Function(LiveIntentBlocked) _then) = _$LiveIntentBlockedCopyWithImpl;
@useResult
$Res call({
 LiveIntentBlockedReason reason
});




}
/// @nodoc
class _$LiveIntentBlockedCopyWithImpl<$Res>
    implements $LiveIntentBlockedCopyWith<$Res> {
  _$LiveIntentBlockedCopyWithImpl(this._self, this._then);

  final LiveIntentBlocked _self;
  final $Res Function(LiveIntentBlocked) _then;

/// Create a copy of LiveIntentState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reason = null,}) {
  return _then(LiveIntentBlocked(
null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as LiveIntentBlockedReason,
  ));
}


}

/// @nodoc


class LiveIntentFailure implements LiveIntentState {
  const LiveIntentFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of LiveIntentState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LiveIntentFailureCopyWith<LiveIntentFailure> get copyWith => _$LiveIntentFailureCopyWithImpl<LiveIntentFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LiveIntentFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'LiveIntentState.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $LiveIntentFailureCopyWith<$Res> implements $LiveIntentStateCopyWith<$Res> {
  factory $LiveIntentFailureCopyWith(LiveIntentFailure value, $Res Function(LiveIntentFailure) _then) = _$LiveIntentFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$LiveIntentFailureCopyWithImpl<$Res>
    implements $LiveIntentFailureCopyWith<$Res> {
  _$LiveIntentFailureCopyWithImpl(this._self, this._then);

  final LiveIntentFailure _self;
  final $Res Function(LiveIntentFailure) _then;

/// Create a copy of LiveIntentState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(LiveIntentFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

// dart format on

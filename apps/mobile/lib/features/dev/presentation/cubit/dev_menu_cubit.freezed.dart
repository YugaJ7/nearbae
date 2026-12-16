// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'dev_menu_cubit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DevMenuFeedback {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DevMenuFeedback);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DevMenuFeedback()';
}


}

/// @nodoc
class $DevMenuFeedbackCopyWith<$Res>  {
$DevMenuFeedbackCopyWith(DevMenuFeedback _, $Res Function(DevMenuFeedback) __);
}


/// Adds pattern-matching-related methods to [DevMenuFeedback].
extension DevMenuFeedbackPatterns on DevMenuFeedback {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( DevMenuSeeded value)?  seeded,TResult Function( DevMenuCleared value)?  cleared,TResult Function( DevMenuOverrideSaved value)?  overrideSaved,TResult Function( DevMenuOverrideCleared value)?  overrideCleared,TResult Function( DevMenuInvalidCoordinates value)?  invalidCoordinates,TResult Function( DevMenuLocationUnavailable value)?  locationUnavailable,TResult Function( DevMenuForbidden403 value)?  forbidden403,TResult Function( DevMenuFailure value)?  failure,required TResult orElse(),}){
final _that = this;
switch (_that) {
case DevMenuSeeded() when seeded != null:
return seeded(_that);case DevMenuCleared() when cleared != null:
return cleared(_that);case DevMenuOverrideSaved() when overrideSaved != null:
return overrideSaved(_that);case DevMenuOverrideCleared() when overrideCleared != null:
return overrideCleared(_that);case DevMenuInvalidCoordinates() when invalidCoordinates != null:
return invalidCoordinates(_that);case DevMenuLocationUnavailable() when locationUnavailable != null:
return locationUnavailable(_that);case DevMenuForbidden403() when forbidden403 != null:
return forbidden403(_that);case DevMenuFailure() when failure != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( DevMenuSeeded value)  seeded,required TResult Function( DevMenuCleared value)  cleared,required TResult Function( DevMenuOverrideSaved value)  overrideSaved,required TResult Function( DevMenuOverrideCleared value)  overrideCleared,required TResult Function( DevMenuInvalidCoordinates value)  invalidCoordinates,required TResult Function( DevMenuLocationUnavailable value)  locationUnavailable,required TResult Function( DevMenuForbidden403 value)  forbidden403,required TResult Function( DevMenuFailure value)  failure,}){
final _that = this;
switch (_that) {
case DevMenuSeeded():
return seeded(_that);case DevMenuCleared():
return cleared(_that);case DevMenuOverrideSaved():
return overrideSaved(_that);case DevMenuOverrideCleared():
return overrideCleared(_that);case DevMenuInvalidCoordinates():
return invalidCoordinates(_that);case DevMenuLocationUnavailable():
return locationUnavailable(_that);case DevMenuForbidden403():
return forbidden403(_that);case DevMenuFailure():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( DevMenuSeeded value)?  seeded,TResult? Function( DevMenuCleared value)?  cleared,TResult? Function( DevMenuOverrideSaved value)?  overrideSaved,TResult? Function( DevMenuOverrideCleared value)?  overrideCleared,TResult? Function( DevMenuInvalidCoordinates value)?  invalidCoordinates,TResult? Function( DevMenuLocationUnavailable value)?  locationUnavailable,TResult? Function( DevMenuForbidden403 value)?  forbidden403,TResult? Function( DevMenuFailure value)?  failure,}){
final _that = this;
switch (_that) {
case DevMenuSeeded() when seeded != null:
return seeded(_that);case DevMenuCleared() when cleared != null:
return cleared(_that);case DevMenuOverrideSaved() when overrideSaved != null:
return overrideSaved(_that);case DevMenuOverrideCleared() when overrideCleared != null:
return overrideCleared(_that);case DevMenuInvalidCoordinates() when invalidCoordinates != null:
return invalidCoordinates(_that);case DevMenuLocationUnavailable() when locationUnavailable != null:
return locationUnavailable(_that);case DevMenuForbidden403() when forbidden403 != null:
return forbidden403(_that);case DevMenuFailure() when failure != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( int count)?  seeded,TResult Function()?  cleared,TResult Function()?  overrideSaved,TResult Function()?  overrideCleared,TResult Function()?  invalidCoordinates,TResult Function()?  locationUnavailable,TResult Function()?  forbidden403,TResult Function( AppFailure failure)?  failure,required TResult orElse(),}) {final _that = this;
switch (_that) {
case DevMenuSeeded() when seeded != null:
return seeded(_that.count);case DevMenuCleared() when cleared != null:
return cleared();case DevMenuOverrideSaved() when overrideSaved != null:
return overrideSaved();case DevMenuOverrideCleared() when overrideCleared != null:
return overrideCleared();case DevMenuInvalidCoordinates() when invalidCoordinates != null:
return invalidCoordinates();case DevMenuLocationUnavailable() when locationUnavailable != null:
return locationUnavailable();case DevMenuForbidden403() when forbidden403 != null:
return forbidden403();case DevMenuFailure() when failure != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( int count)  seeded,required TResult Function()  cleared,required TResult Function()  overrideSaved,required TResult Function()  overrideCleared,required TResult Function()  invalidCoordinates,required TResult Function()  locationUnavailable,required TResult Function()  forbidden403,required TResult Function( AppFailure failure)  failure,}) {final _that = this;
switch (_that) {
case DevMenuSeeded():
return seeded(_that.count);case DevMenuCleared():
return cleared();case DevMenuOverrideSaved():
return overrideSaved();case DevMenuOverrideCleared():
return overrideCleared();case DevMenuInvalidCoordinates():
return invalidCoordinates();case DevMenuLocationUnavailable():
return locationUnavailable();case DevMenuForbidden403():
return forbidden403();case DevMenuFailure():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( int count)?  seeded,TResult? Function()?  cleared,TResult? Function()?  overrideSaved,TResult? Function()?  overrideCleared,TResult? Function()?  invalidCoordinates,TResult? Function()?  locationUnavailable,TResult? Function()?  forbidden403,TResult? Function( AppFailure failure)?  failure,}) {final _that = this;
switch (_that) {
case DevMenuSeeded() when seeded != null:
return seeded(_that.count);case DevMenuCleared() when cleared != null:
return cleared();case DevMenuOverrideSaved() when overrideSaved != null:
return overrideSaved();case DevMenuOverrideCleared() when overrideCleared != null:
return overrideCleared();case DevMenuInvalidCoordinates() when invalidCoordinates != null:
return invalidCoordinates();case DevMenuLocationUnavailable() when locationUnavailable != null:
return locationUnavailable();case DevMenuForbidden403() when forbidden403 != null:
return forbidden403();case DevMenuFailure() when failure != null:
return failure(_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class DevMenuSeeded implements DevMenuFeedback {
  const DevMenuSeeded(this.count);
  

 final  int count;

/// Create a copy of DevMenuFeedback
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DevMenuSeededCopyWith<DevMenuSeeded> get copyWith => _$DevMenuSeededCopyWithImpl<DevMenuSeeded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DevMenuSeeded&&(identical(other.count, count) || other.count == count));
}


@override
int get hashCode {
    return Object.hash(runtimeType,count);
}

@override
String toString() {
    return 'DevMenuFeedback.seeded(count: $count)';
}


}

/// @nodoc
abstract mixin class $DevMenuSeededCopyWith<$Res> implements $DevMenuFeedbackCopyWith<$Res> {
  factory $DevMenuSeededCopyWith(DevMenuSeeded value, $Res Function(DevMenuSeeded) _then) = _$DevMenuSeededCopyWithImpl;
@useResult
$Res call({
 int count
});




}
/// @nodoc
class _$DevMenuSeededCopyWithImpl<$Res>
    implements $DevMenuSeededCopyWith<$Res> {
  _$DevMenuSeededCopyWithImpl(this._self, this._then);

  final DevMenuSeeded _self;
  final $Res Function(DevMenuSeeded) _then;

/// Create a copy of DevMenuFeedback
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? count = null,}) {
  return _then(DevMenuSeeded(
null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class DevMenuCleared implements DevMenuFeedback {
  const DevMenuCleared();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DevMenuCleared);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DevMenuFeedback.cleared()';
}


}




/// @nodoc


class DevMenuOverrideSaved implements DevMenuFeedback {
  const DevMenuOverrideSaved();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DevMenuOverrideSaved);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DevMenuFeedback.overrideSaved()';
}


}




/// @nodoc


class DevMenuOverrideCleared implements DevMenuFeedback {
  const DevMenuOverrideCleared();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DevMenuOverrideCleared);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DevMenuFeedback.overrideCleared()';
}


}




/// @nodoc


class DevMenuInvalidCoordinates implements DevMenuFeedback {
  const DevMenuInvalidCoordinates();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DevMenuInvalidCoordinates);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DevMenuFeedback.invalidCoordinates()';
}


}




/// @nodoc


class DevMenuLocationUnavailable implements DevMenuFeedback {
  const DevMenuLocationUnavailable();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DevMenuLocationUnavailable);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DevMenuFeedback.locationUnavailable()';
}


}




/// @nodoc


class DevMenuForbidden403 implements DevMenuFeedback {
  const DevMenuForbidden403();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DevMenuForbidden403);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'DevMenuFeedback.forbidden403()';
}


}




/// @nodoc


class DevMenuFailure implements DevMenuFeedback {
  const DevMenuFailure(this.failure);
  

 final  AppFailure failure;

/// Create a copy of DevMenuFeedback
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DevMenuFailureCopyWith<DevMenuFailure> get copyWith => _$DevMenuFailureCopyWithImpl<DevMenuFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DevMenuFailure&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failure);
}

@override
String toString() {
    return 'DevMenuFeedback.failure(failure: $failure)';
}


}

/// @nodoc
abstract mixin class $DevMenuFailureCopyWith<$Res> implements $DevMenuFeedbackCopyWith<$Res> {
  factory $DevMenuFailureCopyWith(DevMenuFailure value, $Res Function(DevMenuFailure) _then) = _$DevMenuFailureCopyWithImpl;
@useResult
$Res call({
 AppFailure failure
});




}
/// @nodoc
class _$DevMenuFailureCopyWithImpl<$Res>
    implements $DevMenuFailureCopyWith<$Res> {
  _$DevMenuFailureCopyWithImpl(this._self, this._then);

  final DevMenuFailure _self;
  final $Res Function(DevMenuFailure) _then;

/// Create a copy of DevMenuFeedback
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? failure = null,}) {
  return _then(DevMenuFailure(
null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}


}

/// @nodoc
mixin _$DevMenuState {

 String get apiBaseUrl; RealtimeConnectionState get socketState; GeoPoint? get overridePoint; bool get isBusy; DevMenuFeedback? get feedback;
/// Create a copy of DevMenuState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DevMenuStateCopyWith<DevMenuState> get copyWith => _$DevMenuStateCopyWithImpl<DevMenuState>(this as DevMenuState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DevMenuState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DevMenuState&&(identical(other.apiBaseUrl, _this.apiBaseUrl) || other.apiBaseUrl == _this.apiBaseUrl)&&(identical(other.socketState, _this.socketState) || other.socketState == _this.socketState)&&(identical(other.overridePoint, _this.overridePoint) || other.overridePoint == _this.overridePoint)&&(identical(other.isBusy, _this.isBusy) || other.isBusy == _this.isBusy)&&(identical(other.feedback, _this.feedback) || other.feedback == _this.feedback));
}


@override
int get hashCode {
  final _this = this as DevMenuState;
  return Object.hash(runtimeType,_this.apiBaseUrl,_this.socketState,_this.overridePoint,_this.isBusy,_this.feedback);
}



}

/// @nodoc
abstract mixin class $DevMenuStateCopyWith<$Res>  {
  factory $DevMenuStateCopyWith(DevMenuState value, $Res Function(DevMenuState) _then) = _$DevMenuStateCopyWithImpl;
@useResult
$Res call({
 String apiBaseUrl, RealtimeConnectionState socketState, GeoPoint? overridePoint, bool isBusy, DevMenuFeedback? feedback
});


$DevMenuFeedbackCopyWith<$Res>? get feedback;

}
/// @nodoc
class _$DevMenuStateCopyWithImpl<$Res>
    implements $DevMenuStateCopyWith<$Res> {
  _$DevMenuStateCopyWithImpl(this._self, this._then);

  final DevMenuState _self;
  final $Res Function(DevMenuState) _then;

/// Create a copy of DevMenuState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? apiBaseUrl = null,Object? socketState = null,Object? overridePoint = freezed,Object? isBusy = null,Object? feedback = freezed,}) {
  return _then(DevMenuState(
apiBaseUrl: null == apiBaseUrl ? _self.apiBaseUrl : apiBaseUrl // ignore: cast_nullable_to_non_nullable
as String,socketState: null == socketState ? _self.socketState : socketState // ignore: cast_nullable_to_non_nullable
as RealtimeConnectionState,overridePoint: freezed == overridePoint ? _self.overridePoint : overridePoint // ignore: cast_nullable_to_non_nullable
as GeoPoint?,isBusy: null == isBusy ? _self.isBusy : isBusy // ignore: cast_nullable_to_non_nullable
as bool,feedback: freezed == feedback ? _self.feedback : feedback // ignore: cast_nullable_to_non_nullable
as DevMenuFeedback?,
  ));
}
/// Create a copy of DevMenuState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DevMenuFeedbackCopyWith<$Res>? get feedback {
    if (_self.feedback == null) {
    return null;
  }

  return $DevMenuFeedbackCopyWith<$Res>(_self.feedback!, (value) {
    return _then(_self.copyWith(feedback: value));
  });
}
}


/// Adds pattern-matching-related methods to [DevMenuState].
extension DevMenuStatePatterns on DevMenuState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DevMenuState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DevMenuState() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DevMenuState value)  $default,){
final _that = this;
switch (_that) {
case _DevMenuState():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DevMenuState value)?  $default,){
final _that = this;
switch (_that) {
case _DevMenuState() when $default != null:
return $default(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String apiBaseUrl,  RealtimeConnectionState socketState,  GeoPoint? overridePoint,  bool isBusy,  DevMenuFeedback? feedback)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DevMenuState() when $default != null:
return $default(_that.apiBaseUrl,_that.socketState,_that.overridePoint,_that.isBusy,_that.feedback);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String apiBaseUrl,  RealtimeConnectionState socketState,  GeoPoint? overridePoint,  bool isBusy,  DevMenuFeedback? feedback)  $default,) {final _that = this;
switch (_that) {
case _DevMenuState():
return $default(_that.apiBaseUrl,_that.socketState,_that.overridePoint,_that.isBusy,_that.feedback);case _:
  throw StateError('Unexpected subclass');

}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String apiBaseUrl,  RealtimeConnectionState socketState,  GeoPoint? overridePoint,  bool isBusy,  DevMenuFeedback? feedback)?  $default,) {final _that = this;
switch (_that) {
case _DevMenuState() when $default != null:
return $default(_that.apiBaseUrl,_that.socketState,_that.overridePoint,_that.isBusy,_that.feedback);case _:
  return null;

}
}

}

/// @nodoc


class _DevMenuState extends DevMenuState {
  const _DevMenuState({required this.apiBaseUrl, required this.socketState, this.overridePoint, this.isBusy = false, this.feedback}): super._();
  

@override final  String apiBaseUrl;
@override final  RealtimeConnectionState socketState;
@override final  GeoPoint? overridePoint;
@override@JsonKey() final  bool isBusy;
@override final  DevMenuFeedback? feedback;

/// Create a copy of DevMenuState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DevMenuStateCopyWith<_DevMenuState> get copyWith => __$DevMenuStateCopyWithImpl<_DevMenuState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DevMenuState&&(identical(other.apiBaseUrl, apiBaseUrl) || other.apiBaseUrl == apiBaseUrl)&&(identical(other.socketState, socketState) || other.socketState == socketState)&&(identical(other.overridePoint, overridePoint) || other.overridePoint == overridePoint)&&(identical(other.isBusy, isBusy) || other.isBusy == isBusy)&&(identical(other.feedback, feedback) || other.feedback == feedback));
}


@override
int get hashCode {
    return Object.hash(runtimeType,apiBaseUrl,socketState,overridePoint,isBusy,feedback);
}



}

/// @nodoc
abstract mixin class _$DevMenuStateCopyWith<$Res> implements $DevMenuStateCopyWith<$Res> {
  factory _$DevMenuStateCopyWith(_DevMenuState value, $Res Function(_DevMenuState) _then) = __$DevMenuStateCopyWithImpl;
@override @useResult
$Res call({
 String apiBaseUrl, RealtimeConnectionState socketState, GeoPoint? overridePoint, bool isBusy, DevMenuFeedback? feedback
});


@override $DevMenuFeedbackCopyWith<$Res>? get feedback;

}
/// @nodoc
class __$DevMenuStateCopyWithImpl<$Res>
    implements _$DevMenuStateCopyWith<$Res> {
  __$DevMenuStateCopyWithImpl(this._self, this._then);

  final _DevMenuState _self;
  final $Res Function(_DevMenuState) _then;

/// Create a copy of DevMenuState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? apiBaseUrl = null,Object? socketState = null,Object? overridePoint = freezed,Object? isBusy = null,Object? feedback = freezed,}) {
  return _then(_DevMenuState(
apiBaseUrl: null == apiBaseUrl ? _self.apiBaseUrl : apiBaseUrl // ignore: cast_nullable_to_non_nullable
as String,socketState: null == socketState ? _self.socketState : socketState // ignore: cast_nullable_to_non_nullable
as RealtimeConnectionState,overridePoint: freezed == overridePoint ? _self.overridePoint : overridePoint // ignore: cast_nullable_to_non_nullable
as GeoPoint?,isBusy: null == isBusy ? _self.isBusy : isBusy // ignore: cast_nullable_to_non_nullable
as bool,feedback: freezed == feedback ? _self.feedback : feedback // ignore: cast_nullable_to_non_nullable
as DevMenuFeedback?,
  ));
}

/// Create a copy of DevMenuState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DevMenuFeedbackCopyWith<$Res>? get feedback {
    if (_self.feedback == null) {
    return null;
  }

  return $DevMenuFeedbackCopyWith<$Res>(_self.feedback!, (value) {
    return _then(_self.copyWith(feedback: value));
  });
}
}

// dart format on
